package com.ticketdesk.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.ticketdesk.entites.ErrorLogEntity;

public interface ErrorLogRepository extends JpaRepository<ErrorLogEntity, String> {
}
