package com.cloudscheduler.model;

import java.sql.Timestamp;

public class CloudNode {
    private int id;
    private String nodeName;
    private String provider;
    private double cpuCapacity;
    private double memoryCapacity;
    private double bandwidth;
    private double cpuUsed;
    private double memoryUsed;
    private String status;
    private double costPerUnit;
    private String location;
    private Timestamp createdAt;

    public CloudNode() {}

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNodeName() { return nodeName; }
    public void setNodeName(String nodeName) { this.nodeName = nodeName; }

    public String getProvider() { return provider; }
    public void setProvider(String provider) { this.provider = provider; }

    public double getCpuCapacity() { return cpuCapacity; }
    public void setCpuCapacity(double cpuCapacity) { this.cpuCapacity = cpuCapacity; }

    public double getMemoryCapacity() { return memoryCapacity; }
    public void setMemoryCapacity(double memoryCapacity) { this.memoryCapacity = memoryCapacity; }

    public double getBandwidth() { return bandwidth; }
    public void setBandwidth(double bandwidth) { this.bandwidth = bandwidth; }

    public double getCpuUsed() { return cpuUsed; }
    public void setCpuUsed(double cpuUsed) { this.cpuUsed = cpuUsed; }

    public double getMemoryUsed() { return memoryUsed; }
    public void setMemoryUsed(double memoryUsed) { this.memoryUsed = memoryUsed; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public double getCostPerUnit() { return costPerUnit; }
    public void setCostPerUnit(double costPerUnit) { this.costPerUnit = costPerUnit; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public double getCpuAvailable() { return cpuCapacity - cpuUsed; }
    public double getMemoryAvailable() { return memoryCapacity - memoryUsed; }
    public double getLoadScore() { return (cpuUsed + memoryUsed) / 2.0; }
}
