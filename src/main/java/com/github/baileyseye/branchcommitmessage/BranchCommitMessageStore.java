package com.github.baileyseye.branchcommitmessage;

import com.intellij.openapi.components.PersistentStateComponent;
import com.intellij.openapi.components.Service;
import com.intellij.openapi.components.State;
import com.intellij.openapi.components.Storage;
import com.intellij.openapi.components.StoragePathMacros;
import org.jetbrains.annotations.NotNull;
import org.jetbrains.annotations.Nullable;

import java.util.HashMap;
import java.util.Map;

/**
 * Keeps the commit message state the user left on each Git branch.
 *
 * <p>Three states are possible for a branch:</p>
 * <ul>
 *     <li>no entry — the branch has not been visited yet, the plugin may offer
 *     the generated branch name once;</li>
 *     <li>empty string — the user cleared the message on purpose, so the plugin
 *     must not fill it again;</li>
 *     <li>non-empty string — a draft the user typed, restored on return.</li>
 * </ul>
 *
 * <p>The state is stored in the project workspace, so an intentionally emptied
 * message stays empty after an IDE restart as well.</p>
 */
@Service(Service.Level.PROJECT)
@State(name = "BranchCommitMessageStore", storages = @Storage(StoragePathMacros.WORKSPACE_FILE))
public final class BranchCommitMessageStore implements PersistentStateComponent<BranchCommitMessageStore.State> {

    private State state = new State();

    public @Nullable String findMessage(@NotNull String branch) {
        return state.messagesByBranch.get(branch);
    }

    public void rememberMessage(@NotNull String branch, @NotNull String message) {
        state.messagesByBranch.put(branch, message);
    }

    public void forgetMessage(@NotNull String branch) {
        state.messagesByBranch.remove(branch);
    }

    @Override
    public @Nullable State getState() {
        return state;
    }

    @Override
    public void loadState(@NotNull State state) {
        this.state = state;
    }

    public static final class State {

        public Map<String, String> messagesByBranch = new HashMap<>();
    }
}
