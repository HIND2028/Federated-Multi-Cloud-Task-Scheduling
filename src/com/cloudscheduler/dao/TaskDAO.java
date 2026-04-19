package com.cloudscheduler.dao;

import com.cloudscheduler.model.Task;
import com.cloudscheduler.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TaskDAO {

    public boolean createTask(Task task) {
        String sql = "INSERT INTO tasks (user_id, task_name, task_type, task_size, deadline, budget, priority, description, status) VALUES (?,?,?,?,?,?,?,?,'pending')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, task.getUserId());
            ps.setString(2, task.getTaskName());
            ps.setString(3, task.getTaskType());
            ps.setDouble(4, task.getTaskSize());
            ps.setTimestamp(5, task.getDeadline());
            ps.setDouble(6, task.getBudget());
            ps.setString(7, task.getPriority());
            ps.setString(8, task.getDescription());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Task> getTasksByUser(int userId) {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT t.*, u.username FROM tasks t JOIN users u ON t.user_id=u.id WHERE t.user_id=? ORDER BY t.submitted_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) tasks.add(extractTask(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }

    public List<Task> getAllTasks() {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT t.*, u.username FROM tasks t JOIN users u ON t.user_id=u.id ORDER BY t.submitted_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) tasks.add(extractTask(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }

    public Task getTaskById(int taskId) {
        String sql = "SELECT t.*, u.username FROM tasks t JOIN users u ON t.user_id=u.id WHERE t.id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return extractTask(rs);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateTaskStatus(int taskId, String status) {
        String sql;
        if ("running".equals(status)) {
            sql = "UPDATE tasks SET status=?, started_at=NOW() WHERE id=?";
        } else if ("completed".equals(status) || "failed".equals(status)) {
            sql = "UPDATE tasks SET status=?, completed_at=NOW() WHERE id=?";
        } else {
            sql = "UPDATE tasks SET status=? WHERE id=?";
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, taskId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public int getTotalTasks() {
        return getCountBySql("SELECT COUNT(*) FROM tasks");
    }

    public int getPendingTasks() {
        return getCountBySql("SELECT COUNT(*) FROM tasks WHERE status='pending'");
    }

    public int getCompletedTasks() {
        return getCountBySql("SELECT COUNT(*) FROM tasks WHERE status='completed'");
    }

    public int getRunningTasks() {
        return getCountBySql("SELECT COUNT(*) FROM tasks WHERE status='running'");
    }

    public int getFailedTasks() {
        return getCountBySql("SELECT COUNT(*) FROM tasks WHERE status='failed'");
    }

    public int getTasksByUserCount(int userId) {
        String sql = "SELECT COUNT(*) FROM tasks WHERE user_id=" + userId;
        return getCountBySql(sql);
    }

    public int getCompletedByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM tasks WHERE user_id=" + userId + " AND status='completed'";
        return getCountBySql(sql);
    }

    private int getCountBySql(String sql) {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public boolean deleteTask(int taskId) {
        String sql = "DELETE FROM tasks WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Task extractTask(ResultSet rs) throws SQLException {
        Task task = new Task();
        task.setId(rs.getInt("id"));
        task.setUserId(rs.getInt("user_id"));
        task.setTaskName(rs.getString("task_name"));
        task.setTaskType(rs.getString("task_type"));
        task.setTaskSize(rs.getDouble("task_size"));
        task.setDeadline(rs.getTimestamp("deadline"));
        task.setBudget(rs.getDouble("budget"));
        task.setPriority(rs.getString("priority"));
        task.setStatus(rs.getString("status"));
        task.setSubmittedAt(rs.getTimestamp("submitted_at"));
        task.setStartedAt(rs.getTimestamp("started_at"));
        task.setCompletedAt(rs.getTimestamp("completed_at"));
        task.setDescription(rs.getString("description"));
        try { task.setUsername(rs.getString("username")); } catch(SQLException ignored) {}
        return task;
    }
}
