package com.github.baileyseye.branchcommitmessage;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class BranchCommitMessageStoreTest {

    @Test
    void remembersDraftPerBranch() {
        BranchCommitMessageStore store = new BranchCommitMessageStore();
        store.rememberMessage("feature/one", "feature/one\n\nadded something");

        assertEquals("feature/one\n\nadded something", store.findMessage("feature/one"));
        assertNull(store.findMessage("feature/two"));
    }

    @Test
    void remembersExplicitlyEmptyMessage() {
        BranchCommitMessageStore store = new BranchCommitMessageStore();
        store.rememberMessage("feature/one", "feature/one\n\nadded something");

        store.rememberMessage("feature/one", "");

        assertEquals("", store.findMessage("feature/one"));
    }

    @Test
    void forgetsMessageSoBranchIsTreatedAsNew() {
        BranchCommitMessageStore store = new BranchCommitMessageStore();
        store.rememberMessage("feature/one", "feature/one\n\nadded something");

        store.forgetMessage("feature/one");

        assertNull(store.findMessage("feature/one"));
    }
}
