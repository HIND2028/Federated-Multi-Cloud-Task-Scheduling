package com.cloudscheduler.dao;

import com.cloudscheduler.model.CloudNode;
import com.cloudscheduler.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CloudNodeDAO {

    public List<CloudNode> getAllNodes() {
        List<CloudNode> nodes = new ArrayList<>();
        String sql = "SELECT * FROM cloud_nodes ORDER BY provider, node_name";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) nodes.add(extractNode(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return nodes;
    }

    public List<CloudNode> getOnlineNodes() {
        List<CloudNode> nodes = new ArrayList<>();
        String sql = "SELECT * FROM cloud_nodes WHERE status='online' ORDER BY provider";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) nodes.add(extractNode(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        return nodes;
    }

    public CloudNode getNodeById(int id) {
        String sql = "SELECT * FROM cloud_nodes WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return extractNode(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public boolean updateNodeLoad(int nodeId, double cpuUsed, double memoryUsed) {
        String sql = "UPDATE cloud_nodes SET cpu_used=?, memory_used=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, cpuUsed);
            ps.setDouble(2, memoryUsed);
            ps.setInt(3, nodeId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }

    public int getTotalNodes() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM cloud_nodes")) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    public int getOnlineNodeCount() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM cloud_nodes WHERE status='online'")) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    public double getAvgCpuUsage() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT AVG(cpu_used) FROM cloud_nodes WHERE status='online'")) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    public double getAvgMemoryUsage() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT AVG(memory_used) FROM cloud_nodes WHERE status='online'")) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    private CloudNode extractNode(ResultSet rs) throws SQLException {
        CloudNode node = new CloudNode();
        node.setId(rs.getInt("id"));
        node.setNodeName(rs.getString("node_name"));
        node.setProvider(rs.getString("provider"));
        node.setCpuCapacity(rs.getDouble("cpu_capacity"));
        node.setMemoryCapacity(rs.getDouble("memory_capacity"));
        node.setBandwidth(rs.getDouble("bandwidth"));
        node.setCpuUsed(rs.getDouble("cpu_used"));
        node.setMemoryUsed(rs.getDouble("memory_used"));
        node.setStatus(rs.getString("status"));
        node.setCostPerUnit(rs.getDouble("cost_per_unit"));
        node.setLocation(rs.getString("location"));
        node.setCreatedAt(rs.getTimestamp("created_at"));
        return node;
    }
}
