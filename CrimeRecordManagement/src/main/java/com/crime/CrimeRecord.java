package com.crime;

public class CrimeRecord {

    private int    id;
    private String caseId;
    private String criminalName;
    private String gender;
    private int    age;
    private String address;
    private String crimeType;
    private String location;
    private String status;

    // Date/Time fields
    private String incidentDatetime;
    private String createdAt;
    private String closedAt;

    // Extra fields
    private String arrestingOfficer;
    private String description;
    private String evidenceNotes;

    // ── Getters ──────────────────────────────────────
    public int    getId()               { return id; }
    public String getCaseId()           { return caseId; }
    public String getCriminalName()     { return criminalName; }
    public String getGender()           { return gender; }
    public int    getAge()              { return age; }
    public String getAddress()          { return address; }
    public String getType()             { return crimeType; }
    public String getLocation()         { return location; }
    public String getStatus()           { return status; }
    public String getIncidentDatetime() { return incidentDatetime; }
    public String getCreatedAt()        { return createdAt; }
    public String getClosedAt()         { return closedAt; }
    public String getArrestingOfficer() { return arrestingOfficer; }
    public String getDescription()      { return description; }
    public String getEvidenceNotes()    { return evidenceNotes; }

    // ── Setters ──────────────────────────────────────
    public void setId(int id)                           { this.id = id; }
    public void setCaseId(String caseId)               { this.caseId = caseId; }
    public void setCriminalName(String criminalName)   { this.criminalName = criminalName; }
    public void setGender(String gender)               { this.gender = gender; }
    public void setAge(int age)                        { this.age = age; }
    public void setAddress(String address)             { this.address = address; }
    public void setCrimeType(String crimeType)         { this.crimeType = crimeType; }
    public void setLocation(String location)           { this.location = location; }
    public void setStatus(String status)               { this.status = status; }
    public void setIncidentDatetime(String v)          { this.incidentDatetime = v; }
    public void setCreatedAt(String v)                 { this.createdAt = v; }
    public void setClosedAt(String v)                  { this.closedAt = v; }
    public void setArrestingOfficer(String v)          { this.arrestingOfficer = v; }
    public void setDescription(String v)               { this.description = v; }
    public void setEvidenceNotes(String v)             { this.evidenceNotes = v; }
}