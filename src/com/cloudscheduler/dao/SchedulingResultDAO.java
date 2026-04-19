package com.cloudscheduler.dao;

import com.cloudscheduler.model.SchedulingResult;
import com.cloudscheduler.util.DBConnection;
import java.sql.*;
import java.util.*;

public class SchedulingResultDAO {

    public boolean saveResult(SchedulingResult sr) {
        String sql = "INSERT INTO scheduling_results (task_id, node_id, algorithm_used, execution_time, cost, cpu_utilized, memory_utilized, pareto_rank, rl_reward, load_balance_score) VALUES (?,?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, sr.getTaskId());
            ps.setInt(2, sr.getNodeId());
            ps.setString(3, sr.getAlgorithmUsed());
            ps.setDouble(4, sr.getExecutionTime());
            ps.setDouble(5, sr.getCost());
            ps.setDouble(6, sr.getCpuUtilized());
            ps.setDouble(7, sr.getMemoryUtilized());
            ps.setInt(8, sr.getParetoRank());
            ps.setDouble(9, sr.getRlReward());
            ps.setDouble(10, sr.getLoadBalanceScore());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public List<SchedulingResult> getAllResults() {
        List<SchedulingResult> list = new ArrayList<>();
        String sql = "SELECT sr.*, t.task_name, cn.node_name, cn.provider FROM scheduling_results sr " +
                     "JOIN tasks t ON sr.task_id=t.id JOIN cloud_nodes cn ON sr.node_id=cn.id ORDER BY sr.scheduled_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(extract(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<SchedulingResult> getResultsByUser(int userId) {
        List<SchedulingResult> list = new ArrayList<>();
        String sql = "SELECT sr.*, t.task_name, cn.node_name, cn.provider FROM scheduling_results sr " +
                     "JOIN tasks t ON sr.task_id=t.id JOIN cloud_nodes cn ON sr.node_id=cn.id " +
                     "WHERE t.user_id=? ORDER BY sr.scheduled_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(extract(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    public List<Map<String,Object>> getMetricsForCharts() {
        List<Map<String,Object>> data = new ArrayList<>();
        String sql = "SELECT metric_date, total_tasks, completed_tasks, failed_tasks, avg_execution_time, avg_cost, " +
                     "avg_cpu_usage, avg_memory_usage, throughput, energy_consumption, response_time, " +
                     "cloud_a_load, cloud_b_load, cloud_c_load FROM performance_metrics ORDER BY metric_date ASC LIMIT 30";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String,Object> row = new LinkedHashMap<>();
                row.put("date", rs.getString("metric_date"));
                row.put("total_tasks", rs.getInt("total_tasks"));
                row.put("completed_tasks", rs.getInt("completed_tasks"));
                row.put("failed_tasks", rs.getInt("failed_tasks"));
                row.put("avg_execution_time", rs.getDouble("avg_execution_time"));
                row.put("avg_cost", rs.getDouble("avg_cost"));
                row.put("avg_cpu_usage", rs.getDouble("avg_cpu_usage"));
                row.put("avg_memory_usage", rs.getDouble("avg_memory_usage"));
                row.put("throughput", rs.getDouble("throughput"));
                row.put("energy_consumption", rs.getDouble("energy_consumption"));
                row.put("response_time", rs.getDouble("response_time"));
                row.put("cloud_a_load", rs.getDouble("cloud_a_load"));
                row.put("cloud_b_load", rs.getDouble("cloud_b_load"));
                row.put("cloud_c_load", rs.getDouble("cloud_c_load"));
                data.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return data;
    }

    public double getAvgExecutionTime() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT AVG(execution_time) FROM scheduling_results")) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    public double getAvgCost() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT AVG(cost) FROM scheduling_results")) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    private SchedulingResult extract(ResultSet rs) throws SQLException {
        SchedulingResult sr = new SchedulingResult();
        sr.setId(rs.getInt("id"));
        sr.setTaskId(rs.getInt("task_id"));
        sr.setNodeId(rs.getInt("node_id"));
        sr.setAlgorithmUsed(rs.getString("algorithm_used"));
        sr.setExecutionTime(rs.getDouble("execution_time"));
        sr.setCost(rs.getDouble("cost"));
        sr.setCpuUtilized(rs.getDouble("cpu_utilized"));
        sr.setMemoryUtilized(rs.getDouble("memory_utilized"));
        sr.setParetoRank(rs.getInt("pareto_rank"));
        sr.setRlReward(rs.getDouble("rl_reward"));
        sr.setLoadBalanceScore(rs.getDouble("load_balance_score"));
        sr.setScheduledAt(rs.getTimestamp("scheduled_at"));
        try { sr.setTaskName(rs.getString("task_name")); } catch(SQLException ignored){}
        try { sr.setNodeName(rs.getString("node_name")); } catch(SQLException ignored){}
        try { sr.setProvider(rs.getString("provider")); } catch(SQLException ignored){}
        return sr;
    }
}
