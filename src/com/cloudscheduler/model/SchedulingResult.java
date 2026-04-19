package com.cloudscheduler.model;

import java.sql.Timestamp;

public class SchedulingResult {
    private int id;
    private int taskId;
    private int nodeId;
    private String algorithmUsed;
    private double executionTime;
    private double cost;
    private double cpuUtilized;
    private double memoryUtilized;
    private int paretoRank;
    private double rlReward;
    private double loadBalanceScore;
    private Timestamp scheduledAt;

    // Additional for joins
    private String taskName;
    private String nodeName;
    private String provider;

    public SchedulingResult() {}

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }

    public int getNodeId() { return nodeId; }
    public void setNodeId(int nodeId) { this.nodeId = nodeId; }

    public String getAlgorithmUsed() { return algorithmUsed; }
    public void setAlgorithmUsed(String algorithmUsed) { this.algorithmUsed = algorithmUsed; }

    public double getExecutionTime() { return executionTime; }
    public void setExecutionTime(double executionTime) { this.executionTime = executionTime; }

    public double getCost() { return cost; }
    public void setCost(double cost) { this.cost = cost; }

    public double getCpuUtilized() { return cpuUtilized; }
    public void setCpuUtilized(double cpuUtilized) { this.cpuUtilized = cpuUtilized; }

    public double getMemoryUtilized() { return memoryUtilized; }
    public void setMemoryUtilized(double memoryUtilized) { this.memoryUtilized = memoryUtilized; }

    public int getParetoRank() { return paretoRank; }
    public void setParetoRank(int paretoRank) { this.paretoRank = paretoRank; }

    public double getRlReward() { return rlReward; }
    public void setRlReward(double rlReward) { this.rlReward = rlReward; }

    public double getLoadBalanceScore() { return loadBalanceScore; }
    public void setLoadBalanceScore(double loadBalanceScore) { this.loadBalanceScore = loadBalanceScore; }

    public Timestamp getScheduledAt() { return scheduledAt; }
    public void setScheduledAt(Timestamp scheduledAt) { this.scheduledAt = scheduledAt; }

    public String getTaskName() { return taskName; }
    public void setTaskName(String taskName) { this.taskName = taskName; }

    public String getNodeName() { return nodeName; }
    public void setNodeName(String nodeName) { this.nodeName = nodeName; }

    public String getProvider() { return provider; }
    public void setProvider(String provider) { this.provider = provider; }
}
