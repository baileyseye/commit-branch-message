package com.github.baileyseye.branchcommitmessage;

import com.intellij.openapi.Disposable;
import com.intellij.openapi.application.ApplicationManager;
import com.intellij.openapi.editor.event.DocumentEvent;
import com.intellij.openapi.editor.event.DocumentListener;
import com.intellij.openapi.project.Project;
import com.intellij.openapi.util.Disposer;
import com.intellij.openapi.vcs.changes.LocalChangeList;
import com.intellij.openapi.vcs.ui.CommitMessage;
import com.intellij.ui.EditorTextField;
import com.intellij.util.messages.MessageBusConnection;
import com.intellij.util.ui.UIUtil;
import com.intellij.vcs.commit.CommitMessageUi;
import com.intellij.vcs.commit.DelayedCommitMessageProvider;
import git4idea.GitLocalBranch;
import git4idea.repo.GitRepoInfo;
import git4idea.repo.GitRepository;
import git4idea.repo.GitRepositoryStateChangeListener;
import org.jetbrains.annotations.NotNull;
import org.jetbrains.annotations.Nullable;

import javax.swing.JComponent;
import java.util.Objects;

/**
 * Supplies the current Git branch as the default commit message.
 *
 * <p>The message is {@code branch + "\n\n"}: a subject line, a mandatory blank line,
 * and an empty body line. The caret is moved to the end, i.e. onto the body line.</p>
 *
 * <p>The plugin only helps once per branch. The generated message is inserted when a
 * branch is visited for the first time; after that the text belongs to the user:</p>
 * <ul>
 *     <li>a message the user typed is kept per branch and restored on return;</li>
 *     <li>an emptied message is remembered as empty and is never filled again;</li>
 *     <li>switching to a branch with no history inserts the branch name and the caret
 *     once, so a new branch starts with the familiar subject.</li>
 * </ul>
 */
public final class BranchCommitMessageProvider implements DelayedCommitMessageProvider {

    @Override
    public @Nullable String getCommitMessage(@NotNull LocalChangeList changeList,
                                              @NotNull Project project) {
        String branch = GitBranchResolver.resolve(project);
        if (branch == null) {
            return null;
        }

        String savedMessage = project.getService(BranchCommitMessageStore.class).findMessage(branch);
        if (savedMessage == null) {
            return formatMessage(branch);
        }
        // An empty saved message means the user cleared it on purpose: keep it empty.
        return savedMessage.isBlank() ? null : savedMessage;
    }

    @Override
    public void init(@NotNull Project project,
                     @NotNull CommitMessageUi commitUi,
                     @NotNull Disposable disposable) {
        EditorTextField editorField = findEditorField(commitUi);
        new Controller(project, commitUi, editorField, disposable).start();
    }

    static @NotNull String formatMessage(@NotNull String branch) {
        // Subject, blank line, and an empty body line. Git uses the blank line
        // to separate the commit subject from the commit body.
        return branch + "\n\n";
    }

    /**
     * Tells whether the text is the subject the plugin generates for the branch,
     * with or without the trailing blank lines the platform may trim.
     */
    static boolean isGeneratedMessage(@NotNull String text, @NotNull String branch) {
        return text.equals(formatMessage(branch)) || text.equals(branch);
    }

    private static @Nullable EditorTextField findEditorField(@NotNull CommitMessageUi commitUi) {
        if (commitUi instanceof CommitMessage commitMessage) {
            return commitMessage.getEditorField();
        }
        if (commitUi instanceof JComponent component) {
            return UIUtil.findComponentOfType(component, EditorTextField.class);
        }
        return null;
    }

    private static final class Controller {

        private final Project project;
        private final CommitMessageUi commitUi;
        private final @Nullable EditorTextField editorField;
        private final BranchCommitMessageStore store;

        /** Branch whose message is currently shown in the commit UI. */
        private @Nullable String currentBranch;

        /** Prevents our own setText() call from being treated as a user edit. */
        private boolean applying;

        /** Set when the commit message policy owning this UI is disposed. */
        private boolean disposed;

        private Controller(@NotNull Project project,
                           @NotNull CommitMessageUi commitUi,
                           @Nullable EditorTextField editorField,
                           @NotNull Disposable disposable) {
            this.project = project;
            this.commitUi = commitUi;
            this.editorField = editorField;
            this.store = project.getService(BranchCommitMessageStore.class);

            Disposer.register(disposable, () -> disposed = true);

            // The connection is disposed together with the commit UI message policy.
            MessageBusConnection connection = project.getMessageBus().connect(disposable);
            connection.subscribe(GitRepository.GIT_REPO_STATE_CHANGE, new GitRepositoryStateChangeListener() {
                @Override
                public void repositoryChanged(@NotNull GitRepository repository,
                                              @NotNull GitRepoInfo oldInfo,
                                              @NotNull GitRepoInfo newInfo) {
                    if (!Objects.equals(branchName(oldInfo), branchName(newInfo))) {
                        scheduleBranchRefresh();
                    }
                }

                @Override
                public void repositoryCreated(@NotNull GitRepository repository,
                                              @NotNull GitRepoInfo info) {
                    scheduleBranchRefresh();
                }
            });
        }

        private void start() {
            currentBranch = GitBranchResolver.resolve(project);

            installDocumentListener();

            // The commit message policy sets the provider message right after
            // DelayedCommitMessageProvider.init(). Run after that to fix the caret.
            ApplicationManager.getApplication().invokeLater(this::applyInitialState);
        }

        private void applyInitialState() {
            if (isDisposed()) {
                return;
            }

            String branch = GitBranchResolver.resolve(project);
            if (branch == null) {
                return;
            }
            currentBranch = branch;

            String currentText = commitUi.getText();
            String savedMessage = store.findMessage(branch);
            if (savedMessage != null) {
                if (savedMessage.isBlank()) {
                    // The user removed the message on this branch on purpose.
                    if (!currentText.isBlank()) {
                        applyMessage("");
                    }
                    return;
                }
                if (!savedMessage.equals(currentText)) {
                    applyMessage(savedMessage);
                } else {
                    moveCaretToEnd();
                }
                return;
            }

            // The branch has no history yet: help once.
            if (currentText.isBlank()) {
                applyBranch(branch);
            } else if (isGeneratedMessage(currentText, branch)) {
                moveCaretToEnd();
            } else {
                // A message restored by the platform becomes the branch's draft.
                store.rememberMessage(branch, currentText);
            }
        }

        private void scheduleBranchRefresh() {
            ApplicationManager.getApplication().invokeLater(this::refreshAfterBranchChange);
        }

        private void refreshAfterBranchChange() {
            if (isDisposed()) {
                return;
            }

            String branch = GitBranchResolver.resolve(project);
            if (branch == null || branch.equals(currentBranch)) {
                // Same branch (fetch, commit, index update): keep the message as is.
                return;
            }
            currentBranch = branch;

            String savedMessage = store.findMessage(branch);
            if (savedMessage == null) {
                // A branch visited for the first time: offer the generated subject.
                applyBranch(branch);
            } else if (savedMessage.isBlank()) {
                // The user cleared the message here; do not put the branch name back.
                applyMessage("");
            } else {
                applyMessage(savedMessage);
            }
        }

        private void applyBranch(@NotNull String branch) {
            applyMessage(formatMessage(branch));
        }

        private void applyMessage(@NotNull String message) {
            boolean previousApplying = applying;
            applying = true;
            try {
                commitUi.setText(message);
                moveCaretToEnd();
            } finally {
                applying = previousApplying;
            }
        }

        private void moveCaretToEnd() {
            if (editorField == null) {
                return;
            }
            int offset = editorField.getDocument().getTextLength();
            editorField.setCaretPosition(offset);
        }

        private void installDocumentListener() {
            if (editorField == null) {
                return;
            }

            editorField.addDocumentListener(new DocumentListener() {
                @Override
                public void documentChanged(@NotNull DocumentEvent event) {
                    if (applying) {
                        return;
                    }
                    rememberCurrentMessage();
                }
            });
        }

        /**
         * Saves the current text as the state of the current branch. A blank message
         * is stored as an explicit "empty" state, so the plugin knows the user does
         * not want the branch name back.
         */
        private void rememberCurrentMessage() {
            if (currentBranch == null) {
                return;
            }

            String currentText = commitUi.getText();
            if (currentText.isBlank()) {
                store.rememberMessage(currentBranch, "");
            } else if (isGeneratedMessage(currentText, currentBranch)) {
                // The untouched generated subject is not a draft: it can always be
                // recreated from the branch name.
                store.forgetMessage(currentBranch);
            } else {
                store.rememberMessage(currentBranch, currentText);
            }
        }

        private boolean isDisposed() {
            return disposed || project.isDisposed();
        }

        private static @Nullable String branchName(@NotNull GitRepoInfo info) {
            GitLocalBranch branch = info.getCurrentBranch();
            return branch == null ? null : branch.getName();
        }
    }
}
