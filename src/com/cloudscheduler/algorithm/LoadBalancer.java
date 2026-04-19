package com.cloudscheduler.algorithm;

import com.cloudscheduler.model.CloudNode;
import java.util.List;

/**
 * Load Balancer - distributes tasks across cloud nodes
 * Supports Round-Robin, Weighted, and NSGA-RL hybrid strategies
 */
public class LoadBalancer {

    private static int roundRobinIndex = 0;

    public enum Strategy { ROUND_ROBIN, WEIGHTED, NSGA_RL }

    /** Round-Robin: cycles through online nodes */
    public static CloudNode roundRobin(List<CloudNode> nodes) {
        if (nodes == null || nodes.isEmpty()) return null;
        CloudNode node = nodes.get(roundRobinIndex % nodes.size());
        roundRobinIndex = (roundRobinIndex + 1) % nodes.size();
        return node;
    }

    /** Weighted: selects node with lowest current load score */
    public static CloudNode weightedLeastLoad(List<CloudNode> nodes) {
        if (nodes == null || nodes.isEmpty()) return null;
        CloudNode best = null;
        double minLoad = Double.MAX_VALUE;
        for (CloudNode node : nodes) {
            double load = node.getLoadScore();
            if (load < minLoad) {
                minLoad = load;
                best = node;
            }
        }
        return best;
    }

    /** Compute load balance score (0-100, higher = more balanced) */
    public static double computeBalanceScore(List<CloudNode> nodes) {
        if (nodes == null || nodes.size() < 2) return 100.0;
        double[] loads = nodes.stream().mapToDouble(CloudNode::getLoadScore).toArray();
        double mean = 0;
        for (double l : loads) mean += l;
        mean /= loads.length;
        double variance = 0;
        for (double l : loads) variance += Math.pow(l - mean, 2);
        variance /= loads.length;
        double stdDev = Math.sqrt(variance);
        return Math.max(0, 100.0 - stdDev);
    }

    /** Simulate load update after task assignment */
    public static void simulateLoadUpdate(CloudNode node, double taskSize) {
        double cpuDelta = Math.min(taskSize * 0.5, node.getCpuCapacity() - node.getCpuUsed());
        double memDelta = Math.min(taskSize * 0.3, node.getMemoryCapacity() - node.getMemoryUsed());
        node.setCpuUsed(Math.min(node.getCpuCapacity(), node.getCpuUsed() + cpuDelta));
        node.setMemoryUsed(Math.min(node.getMemoryCapacity(), node.getMemoryUsed() + memDelta));
    }
}
