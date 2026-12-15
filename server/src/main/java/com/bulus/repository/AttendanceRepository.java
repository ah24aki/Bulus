package com.bulus.repository;

import com.bulus.model.Attendance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface AttendanceRepository extends JpaRepository<Attendance, Long> {

    Optional<Attendance> findByEventIdAndUserId(Long eventId, Long userId);

    List<Attendance> findByUserId(Long userId);

    @Query("SELECT COUNT(a) FROM Attendance a WHERE a.eventId = :eventId")
    long countByEventId(Long eventId);

    void deleteByEventId(Long eventId);
}