package com.github.baileyseye.branchcommitmessage;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class BranchCommitMessageProviderTest {

    @Test
    void formatsBranchAsSubjectFollowedByBlankLine() {
        assertEquals(
                "feature/JIRA-123-login\n\n",
                BranchCommitMessageProvider.formatMessage("feature/JIRA-123-login"));
    }

    @Test
    void keepsSlashesAndDashesInBranchName() {
        assertEquals(
                "bugfix/TEAM-42_fix-parser\n\n",
                BranchCommitMessageProvider.formatMessage("bugfix/TEAM-42_fix-parser"));
    }

    @Test
    void recognisesGeneratedMessageWithBlankLines() {
        assertTrue(BranchCommitMessageProvider.isGeneratedMessage(
                "feature/JIRA-123-login\n\n", "feature/JIRA-123-login"));
    }

    @Test
    void recognisesGeneratedMessageTrimmedByPlatform() {
        assertTrue(BranchCommitMessageProvider.isGeneratedMessage(
                "feature/JIRA-123-login", "feature/JIRA-123-login"));
    }

    @Test
    void doesNotTreatUserDraftAsGeneratedMessage() {
        assertFalse(BranchCommitMessageProvider.isGeneratedMessage(
                "feature/JIRA-123-login\n\nadded something", "feature/JIRA-123-login"));
        assertFalse(BranchCommitMessageProvider.isGeneratedMessage(
                "added something", "feature/JIRA-123-login"));
    }
}
