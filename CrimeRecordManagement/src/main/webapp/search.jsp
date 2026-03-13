<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<style>
.search-hero {
    background: linear-gradient(135deg, #0f172a 0%, #1e3a5f 100%);
    border-radius: 14px;
    padding: 40px 40px 36px;
    margin-bottom: 28px;
    border: 1px solid #1e293b;
}
.search-hero h3 {
    color: #fff;
    font-size: 18px;
    font-weight: 700;
    margin-bottom: 6px;
}
.search-hero p { color: #64748b; font-size: 13px; margin-bottom: 24px; }

.search-input-wrap {
    display: flex;
    gap: 0;
    background: #fff;
    border-radius: 10px;
    overflow: hidden;
    border: 2px solid transparent;
    transition: border-color 0.2s;
    box-shadow: 0 4px 20px rgba(0,0,0,0.2);
}
.search-input-wrap:focus-within { border-color: #6366f1; }
.search-input-wrap input {
    flex: 1;
    border: none;
    padding: 14px 20px;
    font-size: 15px;
    color: #1e293b;
    background: transparent;
}
.search-input-wrap input:focus { outline: none; }
.search-input-wrap input::placeholder { color: #cbd5e1; }
.search-input-wrap button {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; border: none;
    padding: 14px 32px; font-size: 14px; font-weight: 700;
    cursor: pointer; transition: opacity 0.2s; white-space: nowrap;
    letter-spacing: 0.3px;
}
.search-input-wrap button:hover { opacity: 0.88; }

.tip-card {
    background: #fff;
    border: 1px solid #e2e8f0;
    border-radius: 10px;
    padding: 16px 20px;
    display: flex;
    align-items: flex-start;
    gap: 14px;
}
.tip-icon {
    width: 36px; height: 36px; border-radius: 8px;
    background: rgba(99,102,241,0.1);
    display: flex; align-items: center; justify-content: center;
    flex-shrink: 0;
    font-size: 16px; font-weight: 800; color: #6366f1;
}
.tip-card strong { font-size: 13px; color: #1e293b; display: block; margin-bottom: 3px; }
.tip-card span   { font-size: 12px; color: #94a3b8; line-height: 1.6; }

.recent-label {
    font-size: 11px; font-weight: 700; text-transform: uppercase;
    letter-spacing: 1.5px; color: #64748b; margin-bottom: 14px;
}
</style>

<div class="page-header">
    <h2>Search Records</h2>
    <p>Look up a case record by its unique Case ID</p>
</div>

<!-- Search Hero Box -->
<div class="search-hero">
    <h3>Find a Case Record</h3>
    <p>Enter the Case ID assigned when the record was first created</p>
    <form action="SearchRecordServlet" method="get">
        <div class="search-input-wrap">
            <input type="text" name="caseId" placeholder="Enter Case ID  e.g. 1001, 2024-001 ..." required autofocus>
            <button type="submit">Search</button>
        </div>
    </form>
</div>

<!-- Tips Row -->
<div class="row g-3 mb-4">
    <div class="col-md-4">
        <div class="tip-card">
            <div class="tip-icon">1</div>
            <div>
                <strong>Enter Exact Case ID</strong>
                <span>Use the exact numeric or alphanumeric Case ID that was registered in the system.</span>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="tip-card">
            <div class="tip-icon">2</div>
            <div>
                <strong>Case Not Found?</strong>
                <span>Try searching by criminal name using the Criminal Profile page for broader lookups.</span>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="tip-card">
            <div class="tip-icon">3</div>
            <div>
                <strong>View All Records</strong>
                <span>Use the View Records page to browse and filter all registered cases in the system.</span>
            </div>
        </div>
    </div>
</div>

<!-- Quick nav -->
<div class="crms-card" style="padding: 18px 24px;">
    <div class="recent-label">Quick Navigation</div>
    <div class="d-flex gap-2 flex-wrap">
        <a href="viewRecords.jsp"     class="btn-action btn-edit"    style="padding:9px 20px; font-size:13px;">View All Records</a>
        <a href="criminalProfile.jsp" class="btn-action btn-profile" style="padding:9px 20px; font-size:13px;">Criminal Profile Search</a>
        <a href="addRecord.jsp"       class="btn-action btn-history" style="padding:9px 20px; font-size:13px;">Add New Record</a>
    </div>
</div>

</div>
</div>
</body>
</html>
