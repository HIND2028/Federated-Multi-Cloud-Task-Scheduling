package com.cloudscheduler.algorithm;

import com.cloudscheduler.model.CloudNode;
import com.cloudscheduler.util.DBConnection;
import java.sql.*;
import java.util.*;

/**
 * Q-Learning Reinforcement Learning Agent for Cloud Task Scheduling
 * State: (taskPriority, nodeLoadBucket) → Action: nodeIndex → Reward
 */
public class RLAgent {

    private static final double LEARNING_RATE = 0.1;
    private static final double DISCOUNT_FACTOR = 0.9;
    private static final double EPSILON = 0.1; // exploration rate
    private static final double MAX_REWARD = 10.0;

    private Map<String, Map<String, Double>> qTable = new HashMap<>();
    private Random random = new Random();

    public RLAgent() {
        loadQTable();
    }

    /**
     * Select best node using RL (ε-greedy policy)
     */
    public int selectNode(String taskPriority, List<CloudNode> nodes) {
        if (nodes == null || nodes.isEmpty()) return 0;

        String state = buildState(taskPriority, nodes);

        if (random.nextDouble() < EPSILON) {
            // Exploration: random node
            return random.nextInt(nodes.size());
        }

        // Exploitation: best Q-value action
        Map<String, Double> stateActions = qTable.getOrDefault(state, new HashMap<>());
        int bestNode = 0;
        double bestQ = Double.NEGATIVE_INFINITY;
        for (int i = 0; i < nodes.size(); i++) {
            String action = String.valueOf(nodes.get(i).getId());
            double q = stateActions.getOrDefault(action, 0.0);
            if (q > bestQ) { bestQ = q; bestNode = i; }
        }
        return bestNode;
    }

    /**
     * Update Q-table after task execution (reward-based learning)
     */
    public double updateQTable(String taskPriority, List<CloudNode> nodes, int chosenNodeIdx,
                                double executionTime, double cost, boolean success) {
        if (nodes == null || nodes.isEmpty()) return 0;

        String state = buildState(taskPriority, nodes);
        String action = String.valueOf(nodes.get(chosenNodeIdx).getId());

        // Compute reward
        double reward = computeReward(executionTime, cost, success,
                nodes.get(chosenNodeIdx).getLoadScore());

        // Get current Q-value
        qTable.computeIfAbsent(state, k -> new HashMap<>());
        double currentQ = qTable.get(state).getOrDefault(action, 0.0);

        // Get max Q for next state (simplified: same state)
        double maxNextQ = qTable.get(state).values().stream()
                .mapToDouble(Double::doubleValue).max().orElse(0.0);

        // Q-learning update rule
        double newQ = currentQ + LEARNING_RATE * (reward + DISCOUNT_FACTOR * maxNextQ - currentQ);
        qTable.get(state).put(action, newQ);

        // Persist to DB
        saveQValue(state, action, newQ);
        return reward;
    }

    private double computeReward(double executionTime, double cost, boolean success, double loadScore) {
        if (!success) return -MAX_REWARD;

        // Higher reward for lower time, lower cost, lower load
        double timeReward   = Math.max(0, MAX_REWARD - executionTime * 0.5);
        double costReward   = Math.max(0, MAX_REWARD - cost * 2.0);
        double loadReward   = Math.max(0, MAX_REWARD - loadScore * 0.1);
        return (timeReward + costReward + loadReward) / 3.0;
    }

    private String buildState(String taskPriority, List<CloudNode> nodes) {
        // Discretize: avg load bucket (low/med/high)
        double avgLoad = nodes.stream().mapToDouble(CloudNode::getLoadScore).average().orElse(0);
        String loadBucket = avgLoad < 33 ? "low" : avgLoad < 66 ? "med" : "high";
        return taskPriority + "_" + loadBucket;
    }

    /** Load Q-table from MySQL */
    private void loadQTable() {
        String sql = "SELECT state_key, action, q_value FROM rl_states";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                String state = rs.getString("state_key");
                String action = rs.getString("action");
                double qVal = rs.getDouble("q_value");
                qTable.computeIfAbsent(state, k -> new HashMap<>()).put(action, qVal);
            }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    /** Persist Q-value to MySQL */
    private void saveQValue(String state, String action, double qValue) {
        String sql = "INSERT INTO rl_states (state_key, action, q_value, visit_count) VALUES (?,?,?,1) " +
                     "ON DUPLICATE KEY UPDATE q_value=?, visit_count=visit_count+1, last_updated=NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, state);
            ps.setString(2, action);
            ps.setDouble(3, qValue);
            ps.setDouble(4, qValue);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    public Map<String, Map<String, Double>> getQTable() { return qTable; }
}
