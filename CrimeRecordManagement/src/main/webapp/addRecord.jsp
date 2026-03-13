<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<style>
.form-section-title {
    font-size: 11px; font-weight: 700; text-transform: uppercase;
    letter-spacing: 1.5px; color: #6366f1;
    padding: 0 0 10px 0; border-bottom: 1px solid #e2e8f0; margin-bottom: 20px;
}
.field-wrap { margin-bottom: 20px; }
.field-wrap label {
    display: block; font-size: 11px; font-weight: 700;
    text-transform: uppercase; letter-spacing: 0.8px;
    color: #64748b; margin-bottom: 7px;
}
.field-wrap input,
.field-wrap select,
.field-wrap textarea {
    width: 100%; border: 1.5px solid #e2e8f0; border-radius: 8px;
    padding: 11px 14px; font-size: 14px; color: #1e293b;
    background: #fff; transition: border-color 0.2s;
    font-family: 'Segoe UI', sans-serif;
}
.field-wrap textarea { resize: vertical; min-height: 90px; }
.field-wrap input:focus,
.field-wrap select:focus,
.field-wrap textarea:focus {
    outline: none; border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.1);
}

.divider-row { height: 1px; background: #f1f5f9; margin: 24px 0; }

.status-option { display: flex; gap: 12px; }
.status-option label {
    flex: 1; display: flex; align-items: center; gap: 10px;
    padding: 11px 16px; border: 1.5px solid #e2e8f0; border-radius: 8px;
    cursor: pointer; font-size: 14px; font-weight: 600; color: #475569;
    transition: all 0.18s; text-transform: none; letter-spacing: 0; margin-bottom: 0;
}
.status-option input[type="radio"] { display: none; }
.status-option input[type="radio"]:checked + label.open-label   { border-color:#ef4444; background:rgba(239,68,68,0.06);  color:#dc2626; }
.status-option input[type="radio"]:checked + label.closed-label { border-color:#22c55e; background:rgba(34,197,94,0.06);  color:#16a34a; }
.status-dot { width:9px; height:9px; border-radius:50%; flex-shrink:0; }

.form-footer {
    display: flex; align-items: center; gap: 12px;
    padding-top: 24px; border-top: 1px solid #f1f5f9; margin-top: 8px;
}
.btn-save {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; border: none; border-radius: 8px;
    padding: 12px 40px; font-size: 14px; font-weight: 700; cursor: pointer;
    transition: opacity 0.2s;
}
.btn-save:hover { opacity: 0.88; }
.btn-cancel {
    padding: 12px 28px; border-radius: 8px; background: #f1f5f9;
    color: #64748b; font-size: 14px; font-weight: 600; text-decoration: none;
}

.error-alert {
    background: rgba(239,68,68,0.08); border: 1px solid rgba(239,68,68,0.3);
    border-radius: 10px; padding: 14px 18px; color: #dc2626;
    font-size: 13px; font-weight: 600; margin-bottom: 20px;
    display: flex; align-items: center; gap: 10px;
}
.error-dot { width:8px; height:8px; background:#ef4444; border-radius:50%; flex-shrink:0; }

.required-star { color: #ef4444; margin-left: 2px; }
</style>

<!-- Page Header -->
<div class="page-header">
    <h2>Add Crime Record</h2>
    <p>Fill in all required fields to register a new crime record</p>
</div>

<!-- Error Alert -->
<% if ("1".equals(request.getParameter("error"))) { %>
<div class="error-alert">
    <div class="error-dot"></div>
    Failed to save record. Please check all required fields and try again.
</div>
<% } %>

<form action="AddRecordServlet" method="post">
<div class="crms-card" style="padding: 30px 36px;">

    <!-- ── SECTION 1: Case Information ── -->
    <div class="form-section-title">Section 1 &nbsp;—&nbsp; Case Information</div>
    <div class="row g-3">

        <div class="col-md-3">
            <div class="field-wrap">
                <label>Case ID <span class="required-star">*</span></label>
                <input type="text" name="case_id" placeholder="e.g. CR-2024-013" required>
            </div>
        </div>

        <div class="col-md-3">
            <div class="field-wrap">
                <label>Crime Type <span class="required-star">*</span></label>
                <input type="text" name="crime_type" placeholder="e.g. Theft, Fraud, Assault" required>
            </div>
        </div>

        <div class="col-md-3">
            <div class="field-wrap">
                <label>Location <span class="required-star">*</span></label>
                <input type="text" name="location" placeholder="e.g. Mumbai Central" required>
            </div>
        </div>

        <div class="col-md-3">
            <div class="field-wrap">
                <label>Arresting Officer</label>
                <input type="text" name="arresting_officer" placeholder="e.g. Officer Patil">
            </div>
        </div>

        <div class="col-md-5">
            <div class="field-wrap">
                <label>Incident Date &amp; Time <span class="required-star">*</span></label>
                <input type="datetime-local" name="incident_datetime" required>
            </div>
        </div>

        <div class="col-md-4">
            <div class="field-wrap">
                <label>Case Status <span class="required-star">*</span></label>
                <div class="status-option" style="margin-top:2px;">
                    <input type="radio" name="status" id="sOpen"   value="Open"   checked>
                    <label for="sOpen"   class="open-label">  <span class="status-dot" style="background:#ef4444;"></span> Open   </label>
                    <input type="radio" name="status" id="sClosed" value="Closed">
                    <label for="sClosed" class="closed-label"><span class="status-dot" style="background:#22c55e;"></span> Closed </label>
                </div>
            </div>
        </div>

    </div>

    <div class="divider-row"></div>

    <!-- ── SECTION 2: Criminal Information ── -->
    <div class="form-section-title">Section 2 &nbsp;—&nbsp; Criminal Information</div>
    <div class="row g-3">

        <div class="col-md-5">
            <div class="field-wrap">
                <label>Full Name <span class="required-star">*</span></label>
                <input type="text" name="criminal_name" placeholder="e.g. Kiran Goswami" required>
            </div>
        </div>

        <div class="col-md-2">
            <div class="field-wrap">
                <label>Age <span class="required-star">*</span></label>
                <input type="number" name="age" placeholder="e.g. 33" min="1" max="120" required>
            </div>
        </div>

        <div class="col-md-2">
            <div class="field-wrap">
                <label>Gender <span class="required-star">*</span></label>
                <select name="gender">
                    <option value="Male">Male</option>
                    <option value="Female">Female</option>
                    <option value="Other">Other</option>
                </select>
            </div>
        </div>

        <div class="col-md-3">
            <div class="field-wrap">
                <label>Address / Hometown</label>
                <input type="text" name="address" placeholder="e.g. Alkapuri, Vadodara">
            </div>
        </div>

    </div>

    <div class="divider-row"></div>

    <!-- ── SECTION 3: Additional Details ── -->
    <div class="form-section-title">Section 3 &nbsp;—&nbsp; Additional Details</div>
    <div class="row g-3">

        <div class="col-md-6">
            <div class="field-wrap">
                <label>Crime Description</label>
                <textarea name="description" placeholder="Describe what happened, how the crime was committed, any relevant details..."></textarea>
            </div>
        </div>

        <div class="col-md-6">
            <div class="field-wrap">
                <label>Evidence Notes</label>
                <textarea name="evidence_notes" placeholder="List evidence collected: CCTV footage, witness statements, documents..."></textarea>
            </div>
        </div>

    </div>

    <!-- Footer Buttons -->
    <div class="form-footer">
        <button type="submit" class="btn-save">Save Record</button>
        <a href="viewRecords.jsp" class="btn-cancel">Cancel</a>
        <span style="font-size:12px; color:#94a3b8; margin-left:4px;">
            Fields marked <span style="color:#ef4444;">*</span> are required
        </span>
    </div>

</div>
</form>

</div>
</div>
</body>
</html>
