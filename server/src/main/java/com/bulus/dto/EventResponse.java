package com.bulus.dto;

import java.time.LocalDateTime;

public class EventResponse {

    private Long id;
    private String title;
    private String description;
    private String category;
    private double latitude;
    private double longitude;
    private String address;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private Integer capacity;
    private Long organizerId;
    private String organizerName;
    private long attendeeCount;
    private Double distanceKm;
	public Long getId() {
		return id;
	}
	public void setId(Long id) {
		this.id = id;
	}
	public String getTitle() {
		return title;
	}
	public void setTitle(String title) {
		this.title = title;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getCategory() {
		return category;
	}
	public void setCategory(String category) {
		this.category = category;
	}
	public double getLatitude() {
		return latitude;
	}
	public void setLatitude(double latitude) {
		this.latitude = latitude;
	}
	public double getLongitude() {
		return longitude;
	}
	public void setLongitude(double longitude) {
		this.longitude = longitude;
	}
	public String getAddress() {
		return address;
	}
	public void setAddress(String address) {
		this.address = address;
	}
	public LocalDateTime getStartTime() {
		return startTime;
	}
	public void setStartTime(LocalDateTime startTime) {
		this.startTime = startTime;
	}
	public LocalDateTime getEndTime() {
		return endTime;
	}
	public void setEndTime(LocalDateTime endTime) {
		this.endTime = endTime;
	}
	public Integer getCapacity() {
		return capacity;
	}
	public void setCapacity(Integer capacity) {
		this.capacity = capacity;
	}
	public Long getOrganizerId() {
		return organizerId;
	}
	public void setOrganizerId(Long organizerId) {
		this.organizerId = organizerId;
	}
	public String getOrganizerName() {
		return organizerName;
	}
	public void setOrganizerName(String organizerName) {
		this.organizerName = organizerName;
	}
	public long getAttendeeCount() {
		return attendeeCount;
	}
	public void setAttendeeCount(long attendeeCount) {
		this.attendeeCount = attendeeCount;
	}
	public Double getDistanceKm() {
		return distanceKm;
	}
	public void setDistanceKm(Double distanceKm) {
		this.distanceKm = distanceKm;
	}
	public EventResponse(Long id, String title, String description, String category, double latitude, double longitude,
			String address, LocalDateTime startTime, LocalDateTime endTime, Integer capacity, Long organizerId,
			String organizerName, long attendeeCount) {
		super();
		this.id = id;
		this.title = title;
		this.description = description;
		this.category = category;
		this.latitude = latitude;
		this.longitude = longitude;
		this.address = address;
		this.startTime = startTime;
		this.endTime = endTime;
		this.capacity = capacity;
		this.organizerId = organizerId;
		this.organizerName = organizerName;
		this.attendeeCount = attendeeCount;
	}  

   
}