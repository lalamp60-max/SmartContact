<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,model.ImportRow" %>
<%!
private String h(String s) { if (s == null) return ""; return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;"); }
%>
<%
@SuppressWarnings("unchecked") List<ImportRow> rows = (List<ImportRow>) request.getAttribute("importRows");
String token = (String) request.getAttribute("importToken");
if (rows == null || token == null) { response.sendRedirect(request.getContextPath()+"/dashboard?importError=sessionExpired"); return; }
int validCount=0, invalidCount=0, duplicateCount=0;
for (ImportRow r : rows) { if (r.isValid()) validCount++; else invalidCount++; if (r.isDuplicate()) duplicateCount++; }
String cp=request.getContextPath();
%>
<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>CSV Import Preview | Smart Contact</title><link rel="stylesheet" href="<%=cp%>/css/style.css"></head>
<body class="import-preview-page">
<main class="import-preview-container">
  <header class="import-preview-heading"><div><span class="import-eyebrow">SMART CONTACT MANAGEMENT</span><h1>CSV Import Preview</h1><p>Review your records before adding them to your contacts.</p></div><a class="import-back-link" href="<%=cp%>/dashboard">← Back to Dashboard</a></header>
  <section class="import-summary-grid">
    <article class="import-summary-card"><span>Total Rows</span><strong><%=rows.size()%></strong></article>
    <article class="import-summary-card valid"><span>Valid Rows</span><strong><%=validCount%></strong></article>
    <article class="import-summary-card invalid"><span>Invalid Rows</span><strong><%=invalidCount%></strong></article>
    <article class="import-summary-card duplicate"><span>Duplicate Rows</span><strong><%=duplicateCount%></strong></article>
  </section>
  <form method="post" action="<%=cp%>/import-contacts" id="commitImportForm">
    <input type="hidden" name="importToken" value="<%=h(token)%>">
    <section class="import-table-card">
      <div class="import-section-title"><div><h2>Valid Contacts</h2><p>Select the contacts you want to import.</p></div><div class="import-table-actions"><button type="button" class="import-small-btn" id="selectAllRows">Select all</button><button type="button" class="import-small-btn secondary" id="deselectAllRows">Deselect all</button></div></div>
      <% if (validCount==0) { %><div class="import-empty-state">No valid contacts found. Check the invalid report below.</div><% } else { %>
      <div class="import-table-wrap"><table class="import-preview-table"><thead><tr><th>Select</th><th>CSV Row</th><th>Name</th><th>Phone</th><th>Email</th><th>Address</th><th>Favorite</th><th>Group</th></tr></thead><tbody>
      <% for (int i=0;i<rows.size();i++) { ImportRow r=rows.get(i); if (!r.isValid()) continue; %>
      <tr><td><input class="import-row-check" type="checkbox" name="selectedRows" value="<%=i%>" checked></td><td><%=r.getRowNumber()%></td><td><%=h(r.getName())%></td><td><%=h(r.getPhone())%></td><td><%=h(r.getEmail())%></td><td><%=h(r.getAddress())%></td><td><%=r.isFavorite()?"Yes":"No"%></td><td><%=h(r.getGroupName())%></td></tr>
      <% } %></tbody></table></div><% } %>
    </section>
    <section class="import-table-card invalid-card">
      <div class="import-section-title"><div><h2>Invalid Rows</h2><p>These rows will not be imported. Review the exact reason for each row.</p></div><% if (invalidCount>0) { %><a class="import-download-btn" href="<%=cp%>/invalid-import-report?token=<%=h(token)%>">⬇ Download Invalid CSV</a><% } %></div>
      <% if (invalidCount==0) { %><div class="import-empty-state success">All rows passed validation.</div><% } else { %>
      <div class="import-table-wrap"><table class="import-preview-table"><thead><tr><th>CSV Row</th><th>Name</th><th>Phone</th><th>Email</th><th>Group</th><th>Reason</th></tr></thead><tbody>
      <% for (ImportRow r:rows) { if (r.isValid()) continue; %><tr><td><%=r.getRowNumber()%></td><td><%=h(r.getName())%></td><td><%=h(r.getPhone())%></td><td><%=h(r.getEmail())%></td><td><%=h(r.getGroupName())%></td><td><span class="import-error-text"><%=h(r.getErrorMessage())%></span></td></tr><% } %>
      </tbody></table></div><% } %>
    </section>
    <footer class="import-preview-footer"><a class="import-cancel-btn" href="<%=cp%>/dashboard">Cancel Import</a><button type="submit" class="import-confirm-btn" <%=validCount==0?"disabled":""%>>Import Selected Contacts</button></footer>
  </form>
  <p class="import-safety-note">Only selected valid rows will be saved. Invalid rows and unselected rows will remain out of your contacts.</p>
</main>
<script>
(function(){
 const checks=()=>Array.from(document.querySelectorAll('.import-row-check'));
 document.getElementById('selectAllRows')?.addEventListener('click',()=>checks().forEach(c=>c.checked=true));
 document.getElementById('deselectAllRows')?.addEventListener('click',()=>checks().forEach(c=>c.checked=false));
 document.getElementById('commitImportForm')?.addEventListener('submit',function(e){
   const selected=checks().filter(c=>c.checked).length;
   if(!selected){e.preventDefault();alert('Please select at least one valid contact to import.');return;}
   if(!confirm('Import '+selected+' selected contact(s)?')) e.preventDefault();
 });
})();
</script></body></html>
