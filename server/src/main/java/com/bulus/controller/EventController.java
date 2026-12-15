package com.bulus.controller;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import com.bulus.dto.CreateEventRequest;
import com.bulus.dto.EventResponse;
import com.bulus.dto.UserIdRequest;
import com.bulus.model.Attendance;
import com.bulus.model.Event;
import com.bulus.model.User;
import com.bulus.repository.AttendanceRepository;
import com.bulus.repository.EventRepository;
import com.bulus.repository.UserRepository;

@RestController
@RequestMapping("/api/events")
public class EventController {

    private final EventRepository eventRepository;
    private final UserRepository userRepository;
    private final AttendanceRepository attendanceRepository;

    public EventController(EventRepository eventRepository,
                           UserRepository userRepository,
                           AttendanceRepository attendanceRepository) {
        this.eventRepository = eventRepository;
        this.userRepository = userRepository;
        this.attendanceRepository = attendanceRepository;
    }

    // ---------- كل الفعاليات (للخريطة) ----------
    @GetMapping
    public List<EventResponse> getAll() {
        List<Event> events = eventRepository.findAll();
        List<EventResponse> result = new ArrayList<>();
        for (Event e : events) {
            result.add(toResponse(e));
        }
        return result;
    }

    // ---------- فعالية واحدة ----------
    @GetMapping("/{id}")
    public ResponseEntity<Object> getOne(@PathVariable Long id) {
        Optional<Event> found = eventRepository.findById(id);
        if (found.isEmpty()) {
            return errorResponse(HttpStatus.NOT_FOUND, "Etkinlik bulunamadı");
        }
        return ResponseEntity.ok(toResponse(found.get()));
    }

    // ---------- إضافة فعالية ----------
    @PostMapping
    public ResponseEntity<Object> create(@RequestBody CreateEventRequest request) {

        if (request.getTitle() == null || request.getTitle().isBlank()
                || request.getStartTime() == null
                || request.getOrganizerId() == null) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Başlık, tarih ve düzenleyen zorunlu");
        }
        if (!userRepository.existsById(request.getOrganizerId())) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Kullanıcı bulunamadı");
        }

        Event event = new Event();
        event.setTitle(request.getTitle().trim());
        event.setDescription(request.getDescription());
        event.setCategory(request.getCategory());
        event.setLatitude(request.getLatitude());
        event.setLongitude(request.getLongitude());
        event.setAddress(request.getAddress());
        event.setStartTime(request.getStartTime());
        event.setEndTime(request.getEndTime());
        event.setCapacity(request.getCapacity());
        event.setOrganizerId(request.getOrganizerId());

        Event saved = eventRepository.save(event);
        return ResponseEntity.status(HttpStatus.CREATED).body(toResponse(saved));
    }

    // ---------- حذف فعالية (للمنظّم فقط) ----------
    @Transactional
    @DeleteMapping("/{id}")
    public ResponseEntity<Object> delete(@PathVariable Long id, @RequestParam Long userId) {

        Optional<Event> found = eventRepository.findById(id);
        if (found.isEmpty()) {
            return errorResponse(HttpStatus.NOT_FOUND, "Etkinlik bulunamadı");
        }

        Event event = found.get();
        if (!event.getOrganizerId().equals(userId)) {
            return errorResponse(HttpStatus.FORBIDDEN, "Yalnızca düzenleyen silebilir");
        }

        attendanceRepository.deleteByEventId(id);
        eventRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    // ---------- الانضمام لفعالية ----------
    @PostMapping("/{id}/join")
    public ResponseEntity<Object> join(@PathVariable Long id, @RequestBody UserIdRequest request) {

        Optional<Event> found = eventRepository.findById(id);
        if (found.isEmpty()) {
            return errorResponse(HttpStatus.NOT_FOUND, "Etkinlik bulunamadı");
        }
        if (request.getUserId() == null || !userRepository.existsById(request.getUserId())) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Kullanıcı bulunamadı");
        }

        // Biten etkinliğe katılım kapalı
        Event target = found.get();
        LocalDateTime end = target.getEndTime() != null ? target.getEndTime() : target.getStartTime().plusHours(3);
        if (LocalDateTime.now().isAfter(end)) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Etkinlik sona erdi");
        }

        // هل انضم من قبل؟
        Optional<Attendance> old = attendanceRepository.findByEventIdAndUserId(id, request.getUserId());
        if (old.isPresent()) {
            return errorResponse(HttpStatus.CONFLICT, "Zaten katıldınız");
        }

        // هل الفعالية ممتلئة؟
        Integer capacity = found.get().getCapacity();
        long count = attendanceRepository.countByEventId(id);
        if (capacity != null && capacity > 0 && count >= capacity) {
            return errorResponse(HttpStatus.CONFLICT, "Kontenjan dolu");
        }

        Attendance attendance = new Attendance();
        attendance.setEventId(id);
        attendance.setUserId(request.getUserId());
        attendanceRepository.save(attendance);

        Map<String, String> body = new HashMap<>();
        body.put("message", "Katılım kaydedildi");
        return ResponseEntity.ok(body);
    }

    // ---------- تسجيل الحضور بـ QR ----------
    @PostMapping("/{id}/checkin")
    public ResponseEntity<Object> checkin(@PathVariable Long id, @RequestBody UserIdRequest request) {

        Optional<Event> foundEvent = eventRepository.findById(id);
        if (foundEvent.isEmpty()) {
            return errorResponse(HttpStatus.NOT_FOUND, "Etkinlik bulunamadı");
        }
        if (request.getUserId() == null || !userRepository.existsById(request.getUserId())) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Kullanıcı bulunamadı");
        }

        // Yoklama yalnızca etkinlikten 1 saat önce başlar, bitiş saatinde kapanır
        Event ev = foundEvent.get();
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime opens = ev.getStartTime().minusHours(1);
        LocalDateTime closes = ev.getEndTime() != null ? ev.getEndTime() : ev.getStartTime().plusHours(3);
        if (now.isBefore(opens)) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Etkinlik henüz başlamadı");
        }
        if (now.isAfter(closes)) {
            return errorResponse(HttpStatus.BAD_REQUEST, "Etkinlik sona erdi");
        }

        Attendance attendance;
        Optional<Attendance> old = attendanceRepository.findByEventIdAndUserId(id, request.getUserId());
        if (old.isPresent()) {
            attendance = old.get();
        } else {
            attendance = new Attendance();
            attendance.setEventId(id);
            attendance.setUserId(request.getUserId());
        }
        attendance.setStatus("ATTENDED");
        attendanceRepository.save(attendance);

        Map<String, String> body = new HashMap<>();
        body.put("message", "Yoklama kaydedildi");
        return ResponseEntity.ok(body);
    }

    // ---------- فعالياتي (انضممت إليها + أنشأتها) ----------
    @GetMapping("/user/{userId}")
    public Map<String, List<EventResponse>> userEvents(@PathVariable Long userId) {

        List<EventResponse> joined = new ArrayList<>();
        List<Attendance> attendances = attendanceRepository.findByUserId(userId);
        for (Attendance a : attendances) {
            Optional<Event> e = eventRepository.findById(a.getEventId());
            if (e.isPresent()) {
                joined.add(toResponse(e.get()));
            }
        }

        List<EventResponse> created = new ArrayList<>();
        List<Event> mine = eventRepository.findByOrganizerId(userId);
        for (Event e : mine) {
            created.add(toResponse(e));
        }

        Map<String, List<EventResponse>> result = new HashMap<>();
        result.put("joined", joined);
        result.put("created", created);
        return result;
    }

    // ---------- الفعاليات القريبة مني ----------
    @GetMapping("/nearby")
    public List<EventResponse> nearby(@RequestParam double lat,
                                      @RequestParam double lng,
                                      @RequestParam(defaultValue = "5") double radiusKm) {

        List<EventResponse> result = new ArrayList<>();
        List<Event> events = eventRepository.findAll();
        for (Event e : events) {
            double distance = distanceKm(lat, lng, e.getLatitude(), e.getLongitude());
            if (distance <= radiusKm) {
                EventResponse r = toResponse(e);
                r.setDistanceKm(Math.round(distance * 100.0) / 100.0);
                result.add(r);
            }
        }
        // رتّب من الأقرب إلى الأبعد
        Collections.sort(result, (a, b) -> Double.compare(a.getDistanceKm(), b.getDistanceKm()));
        return result;
    }

    // ---------- حساب المسافة بالكيلومتر بين نقطتين ----------
    private double distanceKm(double lat1, double lon1, double lat2, double lon2) {
        double earthRadius = 6371;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return earthRadius * c;
    }

    // ---------- تحويل Event إلى EventResponse ----------
    private EventResponse toResponse(Event e) {
        String organizerName = "";
        Optional<User> organizer = userRepository.findById(e.getOrganizerId());
        if (organizer.isPresent()) {
            organizerName = organizer.get().getFullName();
        }
        long count = attendanceRepository.countByEventId(e.getId());

        return new EventResponse(e.getId(), e.getTitle(), e.getDescription(), e.getCategory(),
                e.getLatitude(), e.getLongitude(), e.getAddress(),
                e.getStartTime(), e.getEndTime(), e.getCapacity(),
                e.getOrganizerId(), organizerName, count);
    }

    // ---------- دالة مساعدة لرسائل الخطأ ----------
    private ResponseEntity<Object> errorResponse(HttpStatus status, String message) {
        Map<String, String> body = new HashMap<>();
        body.put("message", message);
        return ResponseEntity.status(status).body(body);
    }
}