package com.github.baileyseye.branchcommitmessage;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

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
}
