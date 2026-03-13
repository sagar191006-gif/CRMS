<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%
if(session.getAttribute("user")==null){
    response.sendRedirect("login.jsp");
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crime Record Management System</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }

body {
    background: #f0f2f5;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    color: #1e293b;
}

/* ── Top Navbar ── */
.top-navbar {
    background: #0f172a;
    padding: 0 28px;
    height: 62px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-bottom: 2px solid #1e3a5f;
    position: sticky;
    top: 0;
    z-index: 100;
    box-shadow: 0 2px 16px rgba(0,0,0,0.5);
}

/* Logo + brand */
.navbar-brand-wrap {
    display: flex;
    align-items: center;
    gap: 12px;
    text-decoration: none;
}
.navbar-logo {
    height: 40px;
    width: auto;
    flex-shrink: 0;
}
.brand-text-wrap {
    display: flex;
    flex-direction: column;
    line-height: 1.2;
}
.brand-title {
    font-size: 14px;
    font-weight: 800;
    color: #fff;
    letter-spacing: 1.8px;
    text-transform: uppercase;
}
.brand-sub {
    font-size: 9.5px;
    color: #475569;
    letter-spacing: 1.2px;
    text-transform: uppercase;
    font-weight: 500;
}

/* Right side of navbar */
.navbar-right {
    display: flex;
    align-items: center;
    gap: 24px;
}
.datetime-block {
    text-align: right;
    line-height: 1.3;
}
.datetime-time {
    font-size: 15px;
    font-weight: 700;
    color: #e2e8f0;
    font-variant-numeric: tabular-nums;
    letter-spacing: 0.5px;
}
.datetime-date {
    font-size: 10px;
    color: #475569;
    text-transform: uppercase;
    letter-spacing: 0.8px;
}
.navbar-divider {
    width: 1px;
    height: 28px;
    background: #1e293b;
}
.officer-block {
    display: flex;
    align-items: center;
    gap: 10px;
}
.officer-avatar {
    width: 32px; height: 32px;
    border-radius: 8px;
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white;
    font-size: 13px;
    font-weight: 700;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}
.officer-info { line-height: 1.25; }
.officer-label { font-size: 9px; color: #475569; text-transform: uppercase; letter-spacing: 1px; }
.officer-name  { font-size: 13px; color: #e2e8f0; font-weight: 600; }

/* ── Layout ── */
.layout-wrapper {
    display: flex;
    min-height: calc(100vh - 62px);
}

/* ── Sidebar ── */
.sidebar {
    width: 220px;
    min-width: 220px;
    background: #0f172a;
    display: flex;
    flex-direction: column;
    padding: 20px 0;
    border-right: 1px solid #1e293b;
}
.sidebar-section-label {
    font-size: 10px;
    letter-spacing: 2px;
    color: #334155;
    text-transform: uppercase;
    padding: 6px 20px;
    margin-top: 10px;
}
.sidebar a {
    display: block;
    padding: 10px 20px;
    color: #94a3b8;
    text-decoration: none;
    font-size: 14px;
    font-weight: 500;
    border-left: 3px solid transparent;
    transition: all 0.18s;
}
.sidebar a:hover {
    color: #e2e8f0;
    background: rgba(255,255,255,0.05);
    border-left-color: #6366f1;
}
.sidebar a.active {
    color: #fff;
    background: rgba(99,102,241,0.15);
    border-left-color: #6366f1;
}
.sidebar a.highlight { color: #f59e0b; border-left-color: transparent; }
.sidebar a.highlight:hover {
    background: rgba(245,158,11,0.1);
    border-left-color: #f59e0b;
}
.sidebar .logout-wrap {
    margin-top: auto;
    padding: 16px;
    border-top: 1px solid #1e293b;
}
.sidebar .logout-wrap a {
    display: block;
    text-align: center;
    background: #dc2626;
    color: white;
    border-radius: 6px;
    padding: 8px;
    font-size: 13px;
    font-weight: 600;
    border-left: none;
    transition: background 0.18s;
}
.sidebar .logout-wrap a:hover { background: #b91c1c; border-left-color: transparent; }

/* ── Main content ── */
.main-content { flex: 1; padding: 28px 32px; overflow-y: auto; }

/* ── Page header ── */
.page-header { margin-bottom: 24px; padding-bottom: 16px; border-bottom: 1px solid #e2e8f0; }
.page-header h2 { font-size: 22px; font-weight: 700; color: #0f172a; margin: 0; }
.page-header p  { font-size: 13px; color: #94a3b8; margin: 4px 0 0; }

/* ── Cards ── */
.crms-card {
    background: #fff;
    border-radius: 12px;
    border: 1px solid #e2e8f0;
    box-shadow: 0 1px 6px rgba(0,0,0,0.06);
    padding: 24px;
    margin-bottom: 24px;
}

/* ── Stat cards ── */
.stat-card {
    background: #fff; border-radius: 12px; border: 1px solid #e2e8f0;
    padding: 22px 20px; display: flex; align-items: center; gap: 18px;
    box-shadow: 0 1px 6px rgba(0,0,0,0.05);
    transition: box-shadow 0.2s, transform 0.2s;
}
.stat-card:hover { box-shadow: 0 6px 20px rgba(0,0,0,0.1); transform: translateY(-2px); }
.stat-icon {
    width: 52px; height: 52px; border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 20px; font-weight: 800; color: white; flex-shrink: 0;
}
.stat-card .stat-num { font-size: 32px; font-weight: 700; line-height: 1; }
.stat-card .stat-lbl { font-size: 12px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; color: #94a3b8; margin-top: 2px; }

/* ── Table ── */
.crms-table { width: 100%; border-collapse: separate; border-spacing: 0; }
.crms-table thead th {
    background: #f8fafc; color: #64748b;
    font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px;
    padding: 12px 16px; border-bottom: 1px solid #e2e8f0;
}
.crms-table tbody td {
    padding: 14px 16px; border-bottom: 1px solid #f1f5f9;
    font-size: 14px; color: #334155; vertical-align: middle;
}
.crms-table tbody tr:last-child td { border-bottom: none; }
.crms-table tbody tr:hover td { background: #f8fafc; }

/* ── Badges ── */
.badge-open   { background: rgba(239,68,68,0.1);  color: #dc2626; border-radius: 6px; padding: 4px 10px; font-size: 12px; font-weight: 600; white-space: nowrap; }
.badge-closed { background: rgba(34,197,94,0.1);  color: #16a34a; border-radius: 6px; padding: 4px 10px; font-size: 12px; font-weight: 600; white-space: nowrap; }

/* ── Action buttons ── */
.btn-action {
    display: inline-block; padding: 5px 14px; border-radius: 6px;
    font-size: 12px; font-weight: 600; text-decoration: none;
    transition: opacity 0.18s; white-space: nowrap;
}
.btn-action:hover { opacity: 0.78; }
.btn-edit    { background: rgba(99,102,241,0.1);  color: #6366f1; }
.btn-history { background: rgba(34,197,94,0.1);   color: #16a34a; }
.btn-profile { background: rgba(245,158,11,0.1);  color: #d97706; }
.btn-delete  { background: rgba(239,68,68,0.1);   color: #dc2626; }

/* ── Form styles ── */
.crms-form label {
    font-size: 12px; font-weight: 700; text-transform: uppercase;
    letter-spacing: 0.5px; color: #64748b; margin-bottom: 6px; display: block;
}
.crms-form .form-control, .crms-form select {
    border: 1.5px solid #e2e8f0; border-radius: 8px;
    padding: 10px 14px; font-size: 14px; color: #1e293b;
    background: #fff; transition: border 0.2s; width: 100%;
}
.crms-form .form-control:focus, .crms-form select:focus {
    outline: none; border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.1);
}
.crms-form .form-group { margin-bottom: 18px; }

.btn-primary-crms {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; border: none; border-radius: 8px;
    padding: 11px 32px; font-size: 14px; font-weight: 600;
    cursor: pointer; transition: opacity 0.2s;
}
.btn-primary-crms:hover { opacity: 0.88; }
.btn-success-crms {
    background: linear-gradient(135deg, #22c55e, #16a34a);
    color: white; border: none; border-radius: 8px;
    padding: 11px 32px; font-size: 14px; font-weight: 600;
    cursor: pointer; transition: opacity 0.2s;
}
.btn-success-crms:hover { opacity: 0.88; }
</style>
</head>
<body>

<%
    // Get officer initials for avatar
    String officerUser = (String) session.getAttribute("user");
    String officerInit = (officerUser != null && officerUser.length() > 0)
        ? String.valueOf(officerUser.charAt(0)).toUpperCase() : "O";
%>

<div class="top-navbar">

    <!-- Logo + Brand -->
    <a href="index.jsp" class="navbar-brand-wrap">
        <!-- Inline SVG Logo (shield badge) -->
        <svg class="navbar-logo" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 140">
            <defs>
                <linearGradient id="sg" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" style="stop-color:#1e3a5f"/>
                    <stop offset="100%" style="stop-color:#0f172a"/>
                </linearGradient>
            </defs>
            <path d="M60 4 L112 24 L112 72 Q112 108 60 132 Q8 108 8 72 L8 24 Z" fill="url(#sg)" stroke="#2d4f7a" stroke-width="1.5"/>
            <path d="M8 58 L112 58 L112 66 L8 66 Z" fill="#ef4444" opacity="0.9"/>
            <path d="M60 16 L100 30 L100 70 Q100 98 60 116 Q20 98 20 70 L20 30 Z" fill="none" stroke="#2d4f7a" stroke-width="1" opacity="0.5"/>
            <circle cx="60" cy="42" r="14" fill="none" stroke="#ef4444" stroke-width="1.5" opacity="0.7"/>
            <polygon points="60,31 62.9,39.1 71.6,39.1 64.8,44.4 67.6,52.5 60,47.2 52.4,52.5 55.2,44.4 48.4,39.1 57.1,39.1" fill="#ef4444"/>
            <text x="60" y="80" text-anchor="middle" font-family="Segoe UI,Arial,sans-serif" font-size="13" font-weight="800" fill="#ffffff" letter-spacing="3">CRMS</text>
            <text x="60" y="96" text-anchor="middle" font-family="Segoe UI,Arial,sans-serif" font-size="5.5" fill="#64748b" letter-spacing="1.5">CRIME RECORD SYSTEM</text>
        </svg>
        <div class="brand-text-wrap">
            <span class="brand-title">Crime Record</span>
            <span class="brand-sub">Management System</span>
        </div>
    </a>

    <!-- Right side -->
    <div class="navbar-right">

        <!-- Live clock -->
        <div class="datetime-block">
            <div class="datetime-time" id="liveClock">--:--:--</div>
            <div class="datetime-date" id="liveDate">Loading...</div>
        </div>

        <div class="navbar-divider"></div>

        <!-- Officer info -->
        <div class="officer-block">
            <div class="officer-avatar"><%= officerInit %></div>
            <div class="officer-info">
                <div class="officer-label">Officer</div>
                <div class="officer-name"><%= officerUser %></div>
            </div>
        </div>

    </div>
</div>

<!-- Live clock script -->
<script>
(function() {
    var days   = ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];
    var months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    function updateClock() {
        var now = new Date();
        var h = String(now.getHours()).padStart(2,'0');
        var m = String(now.getMinutes()).padStart(2,'0');
        var s = String(now.getSeconds()).padStart(2,'0');
        var clockEl = document.getElementById('liveClock');
        var dateEl  = document.getElementById('liveDate');
        if (clockEl) clockEl.textContent = h + ':' + m + ':' + s;
        if (dateEl)  dateEl.textContent  = days[now.getDay()] + ', ' + months[now.getMonth()] + ' ' + now.getDate() + ' ' + now.getFullYear();
    }
    updateClock();
    setInterval(updateClock, 1000);
})();
</script>

<div class="layout-wrapper">
