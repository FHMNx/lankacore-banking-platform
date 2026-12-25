package com.lankacore.account.repository;

import com.lankacore.account.entity.LedgerEntry;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface LedgerEntryRepository extends JpaRepository<LedgerEntry, UUID> {
    // Paginated statement history (newest transactions first)
    Page<LedgerEntry> findByAccountIdOrderByCreatedAtDesc(UUID accountId, Pageable pageable);

    // Fetches both the DEBIT and CREDIT legs of a double-entry transfer
    List<LedgerEntry> findByTransactionReference(String transactionReference);
}
