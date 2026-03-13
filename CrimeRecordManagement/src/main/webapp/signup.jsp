<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CRMS - Create Account</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<style>

* { box-sizing: border-box; margin: 0; padding: 0; }

body {
    min-height: 100vh;
    background: #060d1a;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    overflow: hidden;
}

body::before {
    content: '';
    position: absolute;
    inset: 0;
    background-image:
        linear-gradient(rgba(99,102,241,0.04) 1px, transparent 1px),
        linear-gradient(90deg, rgba(99,102,241,0.04) 1px, transparent 1px);
    background-size: 40px 40px;
    pointer-events: none;
}

body::after {
    content: '';
    position: absolute;
    width: 600px; height: 600px;
    background: radial-gradient(circle, rgba(99,102,241,0.08) 0%, transparent 70%);
    top: -100px; left: -100px;
    pointer-events: none;
}

.orb-right {
    position: absolute;
    width: 500px; height: 500px;
    background: radial-gradient(circle, rgba(239,68,68,0.07) 0%, transparent 70%);
    bottom: -100px; right: -100px;
    pointer-events: none;
}

.login-wrapper {
    position: relative;
    z-index: 10;
    display: flex;
    width: 900px;
    min-height: 580px;
    border-radius: 20px;
    overflow: hidden;
    box-shadow:
        0 0 0 1px rgba(255,255,255,0.06),
        0 32px 80px rgba(0,0,0,0.7);
}

/* ── Left Panel ── */
.login-left {
    flex: 1;
    background: linear-gradient(160deg, #0f1f3d 0%, #0a1628 60%, #060d1a 100%);
    padding: 52px 44px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    border-right: 1px solid rgba(255,255,255,0.06);
    position: relative;
    overflow: hidden;
}

.login-left::before {
    content: '';
    position: absolute;
    top: 0; left: 0;
    width: 100%; height: 3px;
    background: linear-gradient(90deg, transparent, #6366f1, #ef4444, transparent);
}

.logo-area {
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 36px;
}

.logo-svg { width: 60px; height: auto; flex-shrink: 0; }

.logo-text-wrap { line-height: 1.2; }
.logo-title {
    font-size: 18px; font-weight: 800; color: #fff;
    letter-spacing: 1.5px; text-transform: uppercase;
}
.logo-subtitle {
    font-size: 10px; color: #475569;
    letter-spacing: 2px; text-transform: uppercase;
    font-weight: 500; margin-top: 2px;
}

.left-tagline {
    font-size: 26px;
    font-weight: 700;
    color: #fff;
    line-height: 1.35;
    margin-bottom: 14px;
}
.left-tagline span { color: #6366f1; }

.left-desc {
    font-size: 13px;
    color: #475569;
    line-height: 1.75;
    margin-bottom: 32px;
}

.feature-list { list-style: none; margin: 0; padding: 0; }
.feature-list li {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 9px 0;
    border-bottom: 1px solid rgba(255,255,255,0.04);
    font-size: 13px;
    color: #64748b;
}
.feature-list li:last-child { border-bottom: none; }
.feature-dot {
    width: 6px; height: 6px;
    border-radius: 50%;
    background: #6366f1;
    flex-shrink: 0;
}

.left-footer {
    font-size: 11px;
    color: #1e293b;
    margin-top: 36px;
    letter-spacing: 0.5px;
}

/* ── Right Panel ── */
.login-right {
    width: 400px;
    background: #0d1526;
    padding: 48px 44px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}

.login-right .access-label {
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 2.5px;
    text-transform: uppercase;
    color: #6366f1;
    margin-bottom: 10px;
    display: flex;
    align-items: center;
    gap: 8px;
}
.access-label::before {
    content: '';
    display: inline-block;
    width: 20px; height: 2px;
    background: #6366f1;
    border-radius: 2px;
}

.login-right h2 {
    font-size: 24px;
    font-weight: 700;
    color: #f1f5f9;
    margin-bottom: 6px;
}
.login-right .sub {
    font-size: 13px;
    color: #334155;
    margin-bottom: 28px;
}

.field-group { margin-bottom: 16px; }
.field-group label {
    display: block;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1px;
    color: #475569;
    margin-bottom: 8px;
}
.field-group input {
    width: 100%;
    background: #0f1f3d;
    border: 1.5px solid #1e293b;
    border-radius: 10px;
    padding: 13px 16px;
    font-size: 14px;
    color: #e2e8f0;
    transition: border-color 0.2s, box-shadow 0.2s;
}
.field-group input::placeholder { color: #1e3a5f; }
.field-group input:focus {
    outline: none;
    border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.15);
    background: #0f1f3d;
}

/* Password strength indicator */
.strength-bar {
    height: 3px;
    border-radius: 3px;
    background: #1e293b;
    margin-top: 8px;
    overflow: hidden;
}
.strength-fill {
    height: 100%;
    border-radius: 3px;
    width: 0%;
    transition: width 0.3s, background 0.3s;
}
.strength-text {
    font-size: 10px;
    color: #334155;
    margin-top: 4px;
}

.btn-signup {
    width: 100%;
    background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%);
    color: white;
    border: none;
    border-radius: 10px;
    padding: 14px;
    font-size: 14px;
    font-weight: 700;
    cursor: pointer;
    transition: opacity 0.2s, transform 0.15s;
    letter-spacing: 0.5px;
    margin-top: 8px;
    position: relative;
    overflow: hidden;
}
.btn-signup::after {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(135deg, rgba(255,255,255,0.1), transparent);
    opacity: 0;
    transition: opacity 0.2s;
}
.btn-signup:hover { opacity: 0.92; transform: translateY(-1px); }
.btn-signup:hover::after { opacity: 1; }
.btn-signup:active { transform: translateY(0); }

.error-box {
    background: rgba(239,68,68,0.08);
    border: 1px solid rgba(239,68,68,0.25);
    border-radius: 10px;
    padding: 12px 16px;
    margin-top: 14px;
    display: flex;
    align-items: center;
    gap: 10px;
}
.error-box .err-dot {
    width: 8px; height: 8px;
    background: #ef4444;
    border-radius: 50%;
    flex-shrink: 0;
}
.error-box span { font-size: 13px; color: #fca5a5; }

.success-box {
    background: rgba(34,197,94,0.08);
    border: 1px solid rgba(34,197,94,0.25);
    border-radius: 10px;
    padding: 12px 16px;
    margin-top: 14px;
    display: flex;
    align-items: center;
    gap: 10px;
}
.success-box .suc-dot {
    width: 8px; height: 8px;
    background: #22c55e;
    border-radius: 50%;
    flex-shrink: 0;
}
.success-box span { font-size: 13px; color: #86efac; }

.login-link {
    margin-top: 20px;
    padding-top: 18px;
    border-top: 1px solid #0f1e35;
    text-align: center;
    font-size: 13px;
    color: #334155;
}
.login-link a {
    color: #6366f1;
    text-decoration: none;
    font-weight: 600;
}
.login-link a:hover { color: #818cf8; text-decoration: underline; }

.login-right-footer {
    margin-top: 16px;
    font-size: 11px;
    color: #1e293b;
    text-align: center;
    letter-spacing: 0.5px;
}

</style>
</head>
<body>

<div class="orb-right"></div>

<div class="login-wrapper">

    <!-- ── LEFT PANEL ── -->
    <div class="login-left">
        <div>
            <div class="logo-area">
                <svg class="logo-svg" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 140">
                    <defs>
                        <linearGradient id="sg" x1="0%" y1="0%" x2="100%" y2="100%">
                            <stop offset="0%" style="stop-color:#1e3a5f"/>
                            <stop offset="100%" style="stop-color:#0a1628"/>
                        </linearGradient>
                        <linearGradient id="rg" x1="0%" y1="0%" x2="100%" y2="0%">
                            <stop offset="0%" style="stop-color:#ef4444"/>
                            <stop offset="100%" style="stop-color:#dc2626"/>
                        </linearGradient>
                    </defs>
                    <path d="M60 4 L112 24 L112 72 Q112 108 60 132 Q8 108 8 72 L8 24 Z"
                          fill="url(#sg)" stroke="#2d4f7a" stroke-width="1.5"/>
                    <path d="M8 57 L112 57 L112 66 L8 66 Z" fill="url(#rg)" opacity="0.95"/>
                    <path d="M60 16 L100 30 L100 70 Q100 98 60 116 Q20 98 20 70 L20 30 Z"
                          fill="none" stroke="#1e3a5f" stroke-width="1.2" opacity="0.7"/>
                    <circle cx="60" cy="41" r="15" fill="none" stroke="#ef4444" stroke-width="1.2" opacity="0.6"/>
                    <polygon
                        points="60,29 63.1,38.1 72.6,38.1 65.2,43.9 68.3,53 60,47.2 51.7,53 54.8,43.9 47.4,38.1 56.9,38.1"
                        fill="#ef4444"/>
                    <text x="60" y="80" text-anchor="middle"
                          font-family="Segoe UI, Arial, sans-serif"
                          font-size="13" font-weight="800"
                          fill="#ffffff" letter-spacing="3">CRMS</text>
                    <text x="60" y="95" text-anchor="middle"
                          font-family="Segoe UI, Arial, sans-serif"
                          font-size="5.5" fill="#475569" letter-spacing="1.5">CRIME RECORD SYSTEM</text>
                    <circle cx="34" cy="17" r="2" fill="#ef4444" opacity="0.4"/>
                    <circle cx="86" cy="17" r="2" fill="#ef4444" opacity="0.4"/>
                    <line x1="38" y1="17" x2="56" y2="17" stroke="#1e3a5f" stroke-width="0.8"/>
                    <line x1="64" y1="17" x2="82" y2="17" stroke="#1e3a5f" stroke-width="0.8"/>
                </svg>
                <div class="logo-text-wrap">
                    <div class="logo-title">Crime Record</div>
                    <div class="logo-subtitle">Management System</div>
                </div>
            </div>

            <div class="left-tagline">
                Register as an<br>
                <span>Authorized Officer</span>
            </div>

            <div class="left-desc">
                New officer accounts require valid credentials.<br>
                All accounts are subject to administrative review.
            </div>

            <ul class="feature-list">
                <li><span class="feature-dot"></span> Choose a strong, unique password</li>
                <li><span class="feature-dot"></span> Username must be 4+ characters</li>
                <li><span class="feature-dot"></span> Password must be 6+ characters</li>
                <li><span class="feature-dot"></span> Already have an account? Sign in below</li>
                <li><span class="feature-dot" style="background:#ef4444;"></span> Unauthorized registration is prohibited</li>
            </ul>
        </div>

        <div class="left-footer">
           
        </div>
    </div>

    <!-- ── RIGHT PANEL ── -->
    <div class="login-right">

        <div class="access-label">New Registration</div>

        <h2>Create Account</h2>
        <p class="sub">Register your officer credentials below</p>

        <form action="SignupServlet" method="post">

            <div class="field-group">
                <label>Full Name</label>
                <input type="text" name="fullname" placeholder="Enter your full name" required
                       value="<%= request.getParameter("fullname") != null ? request.getParameter("fullname") : "" %>">
            </div>

            <div class="field-group">
                <label>Username</label>
                <input type="text" name="username" placeholder="Choose a username (min 4 chars)" required
                       value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>">
            </div>

            <div class="field-group">
                <label>Password</label>
                <input type="password" name="password" id="passwordInput"
                       placeholder="Choose a password (min 6 chars)" required
                       oninput="checkStrength(this.value)">
                <div class="strength-bar"><div class="strength-fill" id="strengthFill"></div></div>
                <div class="strength-text" id="strengthText">Enter a password</div>
            </div>

            <div class="field-group">
                <label>Confirm Password</label>
                <input type="password" name="confirmPassword" id="confirmInput"
                       placeholder="Re-enter your password" required>
            </div>

            <button type="submit" class="btn-signup" onclick="return validateForm()">Create Account</button>

        </form>

        <%
            String error = request.getParameter("error");
            String success = request.getParameter("success");
            if (error != null) {
                String msg = "Registration failed. Please try again.";
                if (error.equals("exists"))     msg = "Username already taken. Please choose another.";
                if (error.equals("short_user")) msg = "Username must be at least 4 characters.";
                if (error.equals("short_pass")) msg = "Password must be at least 6 characters.";
                if (error.equals("mismatch"))   msg = "Passwords do not match.";
                if (error.equals("empty"))      msg = "All fields are required.";
        %>
        <div class="error-box">
            <div class="err-dot"></div>
            <span><%= msg %></span>
        </div>
        <% } %>

        <% if ("1".equals(success)) { %>
        <div class="success-box">
            <div class="suc-dot"></div>
            <span>Account created! You can now <a href="login.jsp" style="color:#4ade80;">sign in</a>.</span>
        </div>
        <% } %>

        <div class="login-link">
            Already have an account? <a href="login.jsp">Sign In</a>
        </div>

        <div class="login-right-footer">
            Unauthorized access is strictly prohibited and punishable by law.
        </div>

    </div>
</div>

<script>
function checkStrength(val) {
    var fill = document.getElementById('strengthFill');
    var text = document.getElementById('strengthText');
    if (val.length === 0) {
        fill.style.width = '0%'; fill.style.background = '#1e293b';
        text.style.color = '#334155'; text.textContent = 'Enter a password';
    } else if (val.length < 4) {
        fill.style.width = '25%'; fill.style.background = '#ef4444';
        text.style.color = '#fca5a5'; text.textContent = 'Too short';
    } else if (val.length < 6) {
        fill.style.width = '50%'; fill.style.background = '#f59e0b';
        text.style.color = '#fcd34d'; text.textContent = 'Weak';
    } else if (val.length < 10) {
        fill.style.width = '75%'; fill.style.background = '#6366f1';
        text.style.color = '#a5b4fc'; text.textContent = 'Good';
    } else {
        fill.style.width = '100%'; fill.style.background = '#22c55e';
        text.style.color = '#86efac'; text.textContent = 'Strong';
    }
}

function validateForm() {
    var pass = document.getElementById('passwordInput').value;
    var confirm = document.getElementById('confirmInput').value;
    if (pass !== confirm) {
        alert('Passwords do not match!');
        return false;
    }
    return true;
}
</script>

</body>
</html>
