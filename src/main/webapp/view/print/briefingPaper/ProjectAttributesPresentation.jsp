<%@page import="com.vts.pfms.committee.model.Committee"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.LinkedHashMap"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.Date"%>
<%@page import="java.text.Format"%>
<%@page import="com.vts.pfms.NFormatConvertion"%>
<%@page import="java.text.DecimalFormat"%>
<%@page import="com.vts.pfms.FormatConverter"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="com.vts.pfms.model.LabMaster"%>
<%@page import="java.util.List"%>

<%!
// Null/bounds-safe: returns "-" if the row, index or value is missing/blank
static String cell(Object[] row, int idx) {
    if (row == null || idx < 0 || idx >= row.length || row[idx] == null) return "-";
    String s = row[idx].toString().trim();
    return s.isEmpty() ? "-" : s;
}

// Same, but parses a SQL date and formats it. Falls back to the raw text if unparseable
static String dateCell(Object[] row, int idx, SimpleDateFormat in, SimpleDateFormat out) {
    String s = cell(row, idx);
    if ("-".equals(s)) return s;
    try { return out.format(in.parse(s)); } catch (Exception e) { return s; }
}

// Safe list.get(i)
static <T> T at(List<T> list, int i) {
    return (list != null && i >= 0 && i < list.size()) ? list.get(i) : null;
}
%>

<%
DecimalFormat df = new DecimalFormat("####################.##");
FormatConverter fc = new FormatConverter();
SimpleDateFormat sdf = fc.getRegularDateFormat();
SimpleDateFormat sdf1 = fc.getSqlDateFormat();
SimpleDateFormat inputFormat = new SimpleDateFormat("ddMMMyyyy",Locale.ENGLISH);
SimpleDateFormat outputFormat = new SimpleDateFormat("yyyy-MM-dd");
String todayDate=outputFormat.format(new Date()).toString();
int addcount = 0;
NFormatConvertion nfc = new NFormatConvertion();
Format format = com.ibm.icu.text.NumberFormat.getCurrencyInstance(new Locale("en", "in"));

List<Object[]> projectattributeslist = (List<Object[]>) request.getAttribute("projectattributes");
Object[] committeeMetingsCount =  (Object[]) request.getAttribute("committeeMetingsCount");
Committee committeeData = (Committee) request.getAttribute("committeeData");
String CommitteeCode = (committeeData != null && committeeData.getCommitteeShortName() != null)
                       ? committeeData.getCommitteeShortName().trim() : "";

if(projectattributeslist == null){
	projectattributeslist = new ArrayList<Object[]>();
}
String ProjectCode="";
for(int i=0;i<projectattributeslist.size();i++){
	ProjectCode = ProjectCode + cell(projectattributeslist.get(i), 0);
	if(i!=projectattributeslist.size()-1)ProjectCode=ProjectCode+"/";
}

long meetingsSoFar = 0;
try {
    meetingsSoFar = Long.parseLong(cell(committeeMetingsCount, 1));
} catch (Exception ex) { meetingsSoFar = 0; }
String MeetingNo = CommitteeCode+" #"+(meetingsSoFar+1);

List<List<Object[]>> ProjectRevList = (List<List<Object[]>>) request.getAttribute("ProjectRevList");
List<Object[]> projectdatadetails = (List<Object[]>) request.getAttribute("projectdatadetails");
List<List<Object[]>> ebandpmrccount = (List<List<Object[]>>) request.getAttribute("ebandpmrccount");

List<Object[]> ProjectDetail = (List<Object[]>) request.getAttribute("ProjectDetails");
List<String> projectidlist = (List<String>) request.getAttribute("projectidlist");
if(projectidlist == null){
	projectidlist = new ArrayList<String>();
}
LabMaster labInfo=(LabMaster)request.getAttribute("labInfo");
String lablogo = (String)request.getAttribute("lablogo");
String Drdologo = (String)request.getAttribute("Drdologo");
String pdc="";String mainpdc="";

String labCode = session.getAttribute("labcode") != null
                 ? session.getAttribute("labcode").toString().trim() : "";

boolean isDlrl = !"DLRL".equalsIgnoreCase(labCode);
int vspan = isDlrl ? 4 : 12;   // DLRL keeps the old 4-column layout, other labs use the 12-column grid
%>


<%
char ch='a';
for (int z = 0; z < projectidlist.size(); z++) {

	Object[] projectattributes = at(projectattributeslist, z);
	List<Object[]> revs = at(ProjectRevList, z);
	if (revs == null) revs = new ArrayList<Object[]>();

	if (projectattributes == null) {
%>
		<div align="center" class="bp-39">Complete ProjectData Not Found</div>
<%
		continue;
	}

	mainpdc = "PDC:" + dateCell(at(projectattributeslist, 0), 6, sdf1, sdf);
	pdc = pdc + "(PDC:" + dateCell(projectattributes, 6, sdf1, sdf) + ")<br>";

	Object[] projDetail = at(ProjectDetail, z);
%>
			<div class="carousel-item ">
				<div class="content-header row ">
					<div class="col-md-1" ><img class="bp-18"   <%if(Drdologo!=null ){ %> src="data:image/*;base64,<%=Drdologo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> ></div>
					<div class="col-md-1 bp-19" align="left"  ><b class="bp-20"><%=ProjectCode %></b>
					<h6 class="bp-21"><%=pdc %></h6>
					</div>
					<div class="col-md-8"><h3>1<%if(projectidlist.size()>1) {%>(<%=(char)(ch++)%>)<%} %> . Project Attributes </h3></div>
					<div class="col-md-1 bp-22" align="right"  ><b class="bp-20"><%=MeetingNo %></b></div>
					<div class="col-md-1"><img class="bp-18"   <%if(lablogo!=null ){ %> src="data:image/*;base64,<%=lablogo%>" alt="Logo"<%}else{ %> alt="File Not Found" <%} %> >
					</div>
				</div>
				<div class="content" align="center">

					<b class="bp-23">Project : <%= cell(projDetail, 1) %><% if (z != 0) { %>(SUB)<% } %></b>
					<hr class="bp-24">
					<table class="subtables bp-25" <%= isDlrl ? "" : "style=\"table-layout:fixed; width:100%;\"" %>>
						<% if (!isDlrl) { %>
						<colgroup>
							<col style="width:5%;">
							<col style="width:19%;">
							<% for (int c = 0; c < 12; c++) { %><col style="width:6.33%;"><% } %>
						</colgroup>
						<% } %>
						<tr>
							<td class="bp-26">(a)</td>
							<td class="bp-27"><b>Project Title</b></td>
							<td colspan="<%= vspan %>" class="bp-28">
								<%= cell(projectattributes, 1) %><span class="bp-29">PDC -(<%= dateCell(projectattributes, 6, sdf1, sdf) %>)</span></td>
						</tr>
						<tr>
							<td class="bp-30">(b)</td>
							<td class="bp-31"><b>Project Code</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32"><%= cell(projectattributes, 0) %></td>
						</tr>
						<tr>
							<td class="bp-30">(c)</td>
							<td class="bp-31"><b>Category</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32"><%= cell(projectattributes, 14) %></td>
						</tr>
						<tr>
							<td class="bp-30">(d)</td>
							<td class="bp-31"><b>Date of Sanction</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32"><%= dateCell(projectattributes, 3, sdf1, sdf) %></td>
						</tr>
						<tr>
							<td class="bp-33">(e)</td>
							<td class="bp-31"><b>Nodal and Participating Labs</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32">
								<%= "-".equals(cell(projectattributes, 15)) ? "" : cell(projectattributes, 15) %>
							</td>
						</tr>
						<tr>
							<td class="bp-30">(f)</td>
							<td class="bp-31"><b>Objective</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32 bp-34"><%= cell(projectattributes, 4) %></td>
						</tr>
						<tr>
							<td class="bp-30">(g)</td>
							<td class="bp-31"><b>Deliverables</b></td>
							<td colspan="<%= vspan %>" class="prjattr bp-32"><%= cell(projectattributes, 5) %></td>
						</tr>

<%-- ====================== (h) (i) (j) : DIFFERENT UI PER LAB ====================== --%>
<% if (!"DLRL".equalsIgnoreCase(labCode)) { %>

						<%-- ---------- DLRL : Original / Revised layout ---------- --%>
						<%
							boolean hasRev = !revs.isEmpty();
							String origPdc = hasRev ? dateCell(revs.get(0), 12, sdf1, sdf) : "-";
							String currPdc = dateCell(projectattributes, 6, sdf1, sdf);
						%>
						<tr>
						    <td rowspan="2" class="bp-30">(h)</td>
						    <td rowspan="2" class="bp-31"><b>PDC</b></td>
						    <td colspan="2" class="text-center">Original</td>
						    <% if (hasRev) { %>
						        <td colspan="2" class="text-center">Revised</td>
						    <% } %>
						</tr>
						<tr>
						    <% if (hasRev) { %>
						        <td colspan="2" class="prjattr text-center"><%= origPdc %></td>
						        <td colspan="2" class="prjattr text-center"><%= origPdc.equals(currPdc) ? "-" : currPdc %></td>
						    <% } else { %>
						        <td colspan="2" class="prjattr text-center"><%= currPdc %></td>
						    <% } %>
						</tr>

						<tr>
						    <td rowspan="3" class="bp-35">(i)</td>
						    <td rowspan="3" class="pl-1"><b>Cost Breakup( In &#8377; <span class="currency">Lakhs</span>)</b></td>
						    <% if (hasRev) { %>
						        <td class="bp-36">RE Cost</td>
						        <td class="prjattr text-center"><%= cell(revs.get(0), 17) %></td>
						        <td colspan="2" class="prjattr text-center"><%= cell(projectattributes, 8) %></td>
						</tr>
						<tr>
						        <td class="bp-36">FE Cost</td>
						        <td class="prjattr text-center"><%= cell(revs.get(0), 16) %></td>
						        <td colspan="2" class="prjattr text-center"><%= cell(projectattributes, 9) %></td>
						</tr>
						<tr>
						        <td class="bp-36">Total Cost</td>
						        <td class="prjattr text-center"><%= cell(revs.get(0), 11) %></td>
						        <td colspan="2" class="prjattr text-center"><%= cell(projectattributes, 7) %></td>
						</tr>
						    <% } else { %>
						        <td class="bp-36">RE Cost</td>
						        <td class="prjattr"><%= cell(projectattributes, 8) %></td>
						</tr>
						<tr>
						        <td class="bp-36">FE Cost</td>
						        <td class="prjattr"><%= cell(projectattributes, 9) %></td>
						</tr>
						<tr>
						        <td class="bp-36">Total Cost</td>
						        <td class="prjattr"><%= cell(projectattributes, 7) %></td>
						</tr>
						    <% } %>

<% } else { %>

						<%-- ---------- OTHER LABS : Original / Rev. 1 / Rev. 2 / Current, in the same table rows ---------- --%>
						<%
							// revs: index 0 = Original, 1 = Rev. 1, 2 = Rev. 2. Current = projectattributes.
							// If there is no revision at all, Current is used as Original.
							boolean noRev = revs.isEmpty();
							Object[] r0 = at(revs, 0);
							Object[] r1 = at(revs, 1);
							Object[] r2 = at(revs, 2);

							String[] heads   = { "Original", "Rev. 1", "Rev. 2", "Current" };
							String[] pdcVals = {
								noRev ? dateCell(projectattributes, 6, sdf1, sdf) : dateCell(r0, 12, sdf1, sdf),
								dateCell(r1, 12, sdf1, sdf), dateCell(r2, 12, sdf1, sdf),
								dateCell(projectattributes, 6, sdf1, sdf) };
							String[] reVals = {
								noRev ? cell(projectattributes, 8) : cell(r0, 17),
								cell(r1, 17), cell(r2, 17), cell(projectattributes, 8) };
							String[] feVals = {
								noRev ? cell(projectattributes, 9) : cell(r0, 16),
								cell(r1, 16), cell(r2, 16), cell(projectattributes, 9) };
							String[] totVals = {
								noRev ? cell(projectattributes, 7) : cell(r0, 11),
								cell(r1, 11), cell(r2, 11), cell(projectattributes, 7) };
						%>
						<%-- (h) PDC --%>
						<tr>
						    <td rowspan="2" class="bp-30">(h)</td>
						    <td rowspan="2" class="bp-31"><b>PDC</b></td>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="text-center"><b><%= heads[c] %></b></td><% } %>
						</tr>
						<tr>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="prjattr text-center"><%= pdcVals[c] %></td><% } %>
						</tr>

						<%-- (i) Cost Breakup --%>
						<tr>
						    <td rowspan="4" class="bp-35">(i)</td>
						    <td class="pl-1"><b>Cost Breakup( In &#8377; <span class="currency">Lakhs</span>)</b></td>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="text-center"><b><%= heads[c] %></b></td><% } %>
						</tr>
						<tr>
						    <td class="bp-36">RE Cost</td>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="prjattr text-center"><%= reVals[c] %></td><% } %>
						</tr>
						<tr>
						    <td class="bp-36">FE Cost</td>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="prjattr text-center"><%= feVals[c] %></td><% } %>
						</tr>
						<tr>
						    <td class="bp-36">Total Cost</td>
						    <% for (int c = 0; c < 4; c++) { %><td colspan="3" class="prjattr text-center"><%= totVals[c] %></td><% } %>
						</tr>
<% } %>

						<%-- (j) No. of Meetings held : DLRL keeps the old layout --%>
						<% if (isDlrl) { %>
						<tr>
							<td class="bp-33">(j)</td>
							<td class="bp-31"><b>No.of Meetings held</b></td>
							<td colspan="4">
								<%
								    Map<String, Object> ebPmrcMap = new LinkedHashMap<String, Object>();
								    ebPmrcMap.put("PMRB", 0);
								    ebPmrcMap.put("EB", 0);

								    List<Object[]> ebandpmrcsub = at(ebandpmrccount, z);
								    if (ebandpmrcsub != null) {
								        for (Object[] row : ebandpmrcsub) {
								            if (row != null && row.length > 1 && row[0] != null) {
								                ebPmrcMap.put(row[0].toString().trim(), row[1] != null ? row[1] : 0);
								            }
								        }
								    }

								    for (Map.Entry<String, Object> e : ebPmrcMap.entrySet()) {
								%>
								    <b><%= e.getKey() %> : </b>
								    <span><%= e.getValue() %></span> &emsp;&emsp;
								<%  } %>
							</td>
						</tr>
						<% } else { %>
<%-- (j) No. of Meetings held : AB | PMB/EB | PMRB, each shows (Planned/Held) --%>
						<%
							// ebandpmrccount rows: row[0] = committee code, row[1] = held count
							long abCnt = 0, pmbEbCnt = 0, pmrbCnt = 0;
							List<Object[]> ebSub = at(ebandpmrccount, z);
							if (ebSub != null) {
							    for (Object[] row : ebSub) {
							        if (row == null || row.length < 2 || row[0] == null) continue;
							        String code = row[0].toString().trim().toUpperCase();
							        long n = 0;
							        try { n = Long.parseLong(row[1] == null ? "0" : row[1].toString().trim()); } catch (Exception ex) { n = 0; }
							        if ("AB".equals(code)) abCnt += n;
							        else if ("PMB".equals(code) || "EB".equals(code)) pmbEbCnt += n;
							        else if ("PMRB".equals(code)) pmrbCnt += n;
							    }
							}
							String[] mHeads = { "AB", "PMB/EB", "PMRB" };
							// ===== EDIT HERE =====
							// false -> planned meetings counted from Sanction date up to PDC
							// true  -> planned meetings counted from Sanction date up to TODAY
							boolean plannedUptoToday = false;
							// Meeting gap in months: AB = 6, PMB/EB = 6, PMRB = 3
							int[] mGap = { 6, 6, 3 };

							long monthsSpan = 0;
							try {
							    String sanc = cell(projectattributes, 3);
							    String endS = plannedUptoToday ? null : cell(projectattributes, 6);
							    LocalDate startD = LocalDate.parse(sanc.substring(0, 10));
							    LocalDate endD = plannedUptoToday ? LocalDate.now() : LocalDate.parse(endS.substring(0, 10));
							    monthsSpan = Math.max(0, java.time.temporal.ChronoUnit.MONTHS.between(startD, endD));
							} catch (Exception ex) { monthsSpan = 0; }   // missing/bad dates -> 0 planned
							long[] mPlanned = { monthsSpan / mGap[0], monthsSpan / mGap[1], monthsSpan / mGap[2] };
							long[] mHeld = { abCnt, pmbEbCnt, pmrbCnt };
						%>
						<tr>
							<td rowspan="3" class="bp-33">(j)</td>
							<td rowspan="3" class="bp-31"><b>No.of Meetings held</b></td>
							<% for (int c = 0; c < 3; c++) { %><td colspan="4" class="text-center"><b><%= mHeads[c] %></b></td><% } %>
						</tr>
						<tr>
							<% for (int c = 0; c < 3; c++) { %><td colspan="4" class="text-center">(<span style="color:green;">Planned</span>/<span style="color:red;">Held</span>)</td><% } %>
						</tr>
						<tr>
							<% for (int c = 0; c < 3; c++) { %><td colspan="4" class="prjattr text-center"><%= mPlanned[c] %> / <%= mHeld[c] %></td><% } %>
						</tr>

						<% } %>

						<%-- (k) Current Stage : shown for every lab --%>
						<%
							Object[] pd = at(projectdatadetails, z);
							String colorCode = (pd != null && pd.length > 11 && pd[11] != null
							                    && pd[11].toString().matches("#[0-9a-fA-F]{6}"))
							                   ? pd[11].toString() : "#77D970";
							String className = "C" + colorCode.replace("#", "").toUpperCase();
							String stage = (pd != null && pd.length > 10 && pd[10] != null) ? pd[10].toString() : null;
						%>
						<tr>
							<td class="bp-33">(k)</td>
							<td class="bp-37"><b>Current Stage of Project</b></td>
							<td colspan="<%= vspan %>" class="ctm-td <%= className %>">
								<%= stage != null ? "<b>" + stage + "</b>" : "Data Not Found" %>
							</td>
						</tr>
					</table>
				</div>
			</div>
<% } %>