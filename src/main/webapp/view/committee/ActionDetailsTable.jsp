<%@page import="com.vts.pfms.print.model.ProjectExpenditureHead"%>
<%@page import="com.vts.pfms.milestone.model.MilestoneActivityFutureProgress"%>
<%@page import="org.apache.commons.text.StringEscapeUtils"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.LocalDateTime"%>
<%@page import="java.time.LocalDate"%>
<%@page import="com.vts.pfms.FormatConverter"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="com.vts.pfms.master.dto.ProjectFinancialDetails"%>
<%@page import="java.text.Format"%>
<%@page import="java.util.stream.Collectors"%>
<%@page import="com.ibm.icu.text.DecimalFormat"%>
<%@page import="com.vts.pfms.FormatConverter"%>
<%@page import="com.vts.pfms.NFormatConvertion"%>
<%@page import="com.vts.pfms.NFormatConvertion"%>
<%@page import="com.vts.pfms.model.TotalDemand"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.time.temporal.ChronoUnit"%>
<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
	pageEncoding="ISO-8859-1" import="java.util.*"%>
<%!
	// value of row[idx], or "-" when missing/blank
	static String dlrlCell(Object[] row, int idx) {
		if (row == null || idx >= row.length || row[idx] == null) return "-";
		String s = row[idx].toString().trim();
		return s.isEmpty() ? "-" : s;
	}
	// same, HTML safe
	static String dlrlText(Object[] row, int idx) {
		return org.apache.commons.text.StringEscapeUtils.escapeHtml4(dlrlCell(row, idx));
	}
	// same, for a SQL date
	static String dlrlDate(Object[] row, int idx, java.text.SimpleDateFormat in, java.text.SimpleDateFormat out) {
		String s = dlrlCell(row, idx);
		if ("-".equals(s)) return s;
		try { return out.format(in.parse(s)); } catch (Exception e) { return s; }
	}
	// reads a field from a Map or a bean (used for the Expenditure Head data)
	static Object dlrlField(Object source, String name) {
		if (source == null) return null;
		if (source instanceof java.util.Map) return ((java.util.Map<?,?>) source).get(name);
		org.springframework.beans.BeanWrapper bean = new org.springframework.beans.BeanWrapperImpl(source);
		return bean.isReadableProperty(name) ? bean.getPropertyValue(name) : null;
	}
%>
<!DOCTYPE html>
<html>
<head>

<%	

List<ProjectFinancialDetails> projectFinancialDetails =(List<ProjectFinancialDetails>)request.getAttribute("financialDetails");
List<Object[]> envisagedDemandlist = (List<Object[]> )request.getAttribute("envisagedDemandlist");
	Object[] committeescheduleeditdata = (Object[]) request.getAttribute("committeescheduleeditdata");	
	LinkedHashMap< String, ArrayList<Object[]>> actionlist = (LinkedHashMap< String, ArrayList<Object[]>>) request.getAttribute("tableactionlist");
	Object[] projectdetails=(Object[])request.getAttribute("projectdetails");
	Object[] labdetails = (Object[]) request.getAttribute("labdetails");
	List<Object[]> procurementOnDemand = (List<Object[]>)request.getAttribute("procurementOnDemand");
	Object[] divisiondetails=(Object[])request.getAttribute("divisiondetails");
	String projectid= committeescheduleeditdata[9].toString();
	String divisionid= committeescheduleeditdata[16].toString();
	Object[] projectdatadetails = (Object[]) request.getAttribute("projectdatadetails");
	FormatConverter fc=new FormatConverter(); 
	SimpleDateFormat sdf=fc.getRegularDateFormat();
	List<Object[]> procurementOnSanction = (List<Object[]>)request.getAttribute("procurementOnSanction");
	SimpleDateFormat sdf1=fc.getSqlDateFormat(); int addcount=0; 
	List<Object[]> MilestoneDetails6 = (List<Object[]>)request.getAttribute("milestonedatalevel6");
	String levelid= (String) request.getAttribute("levelid");
	Map<Integer,String> treeMapLevOne =(Map<Integer,String>)request.getAttribute("treeMapLevOne");
	Map<Integer,String> treeMapLevTwo =(Map<Integer,String>)request.getAttribute("treeMapLevTwo");
	List<TotalDemand> totalprocurementdetails = (List<TotalDemand>)request.getAttribute("TotalProcurementDetails");
	DecimalFormat df=new DecimalFormat("####################.##");
	Format format = com.ibm.icu.text.NumberFormat.getCurrencyInstance(new Locale("en", "in"));
	List<Object[]> ActionPlanSixMonths = (List<Object[]>)request.getAttribute("ActionPlanSixMonths");
	
	String flagforView=(String)request.getAttribute("flagforView");
	String labcode= (String) session.getAttribute("labcode");
	String committeeshortname = (String) request.getAttribute("committeeshortname");
	
	List<List<Object[]>> overallfinance = (List<List<Object[]>>) request.getAttribute("overallfinance");
	List<String> projectidlist = (List<String>)request.getAttribute("projectidlist");
	List<Object[]> ProjectDetail = (List<Object[]>)request.getAttribute("ProjectDetails");
	List<Object[]> MilestoneActivityMain=(List<Object[]>)request.getAttribute("MilestoneActivityMain0");
	

	Map<Long, MilestoneActivityFutureProgress> futureMap = (Map<Long, MilestoneActivityFutureProgress>) request.getAttribute("futureMap");
	// DLRL : Annexure B, C and D follow points 8, 9 and 10 of the briefing paper
	boolean isDlrl = "DLRL".equalsIgnoreCase(labcode);
%>
<style type="text/css">

p{
  text-align: justify;
  text-justify: inter-word;
}



.break
	{
		page-break-after: always;
	} 
              
 
@page {             
        <% if(labcode.equalsIgnoreCase("ADE")){%> size:790px 1120px ;  <%}else{%>size: 1120px 790px;   <%}%>
          margin-top: 49px;
          margin-left: 39px;
          margin-right: 39px;
          margin-buttom: 49px; 	
          border: 1px solid black;    
         /* @bottom-right {          		
             content: "Page-AI " counter(page) " of " counter(pages);
             margin-bottom: 30px;
             margin-right: 10px;
             font-size: 13px;
          } */
          @top-right {
          		<%if( Long.parseLong(projectid)>0){%>
             content: "<%=projectdetails[1]!=null?StringEscapeUtils.escapeHtml4(projectdetails[1].toString()): " - "%>";
             <%}else if(Long.parseLong(divisionid)>0){%>
               	content: "Division:<%=divisiondetails[1]!=null?StringEscapeUtils.escapeHtml4(divisiondetails[1].toString()): " - "%>";
             <%}else {%>
             	content: "<%=labdetails[1]!=null?StringEscapeUtils.escapeHtml4(labdetails[1].toString()): " - "%>";
             <%}%>
             margin-top: 30px;
             margin-right: 10px;
             font-size: 13px;
          }
          @top-left {
          	margin-top: 30px;
            margin-left: 10px;
            content: "<%=committeescheduleeditdata[11]!=null?StringEscapeUtils.escapeHtml4(committeescheduleeditdata[11].toString()): " - " %>";
            font-size: 13px;
          }            
          
          @top-center { 
          margin-top: 30px;
          content: "<%=committeescheduleeditdata[15]!=null?StringEscapeUtils.escapeHtml4(committeescheduleeditdata[15].toString()): " - "%>"; 
           font-size: 13px;
          
          }
         
          @bottom-center { 
	          margin-bottom: 30px;
	          content: "<%=committeescheduleeditdata[15]!=null?StringEscapeUtils.escapeHtml4(committeescheduleeditdata[15].toString()): " - "%>"; 
          
          }
          
           @bottom-left { 
             font-size: 13px;
	          margin-bottom: 30px;
	          content: "<%=LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss"))%>"; 
	          
          
          }   
          
      <%--     @bottom-left {          		
 			 content : "The info in this Doc. is proprietary of  <%if( Long.parseLong(projectid)>0){%> <%=projectdetails[1]%> <%}else if(Long.parseLong(divisionid)>0){%> Division:<%=divisiondetails[1]%> <%}else {%> <%=labdetails[1]%> <%}%> 	/DRDO , MOD Govt. of India. Unauthorized possession may be liable for prosecution.";
 			 margin-bottom: 30px;
             font-size: 9.5px;
          }  --%>
 }
 
 

 .sth
 {
 	font-size: 16px;
 	border: 1px solid black;
 }
 
 .std
 {
 	text-align: left;
 	border: 1px solid black;
 	padding :3px;
 }
 
 .dlrl-table{
 	width: 1020px;
 	margin: 5px 0px 10px 8px;
 	border-collapse: collapse;
 	table-layout: fixed;
 	font-size: 14px;
 }
 .dlrl-table th, .dlrl-table td{
 	border: 1px solid black;
 	padding: 3px;
 	word-wrap: break-word;
 }
 .dlrl-table th{ text-align: center; }
 .dlrl-small{ font-size: 10px; }
 .dlrl-title{ margin: 8px 0px 0px 8px; text-align: left; font-weight: bold; }
 .dlrl-legend{ font-size: 12px; text-align: right; margin: 0; }
 .currency{ color: #367E18; font-style: italic; }
 .completed{ color: green; font-weight: 700; }
 .completeddelay{ color: #BABD42; font-weight: 700; }
 .assigned{ color: purple; font-weight: 700; }
 .notassign{ color: #AB0072; font-weight: 700; }
 .ongoing{ color: #F66B0E; font-weight: 700; }
 .delay{ color: maroon; font-weight: 700; }
 .inactive{ color: red; font-weight: 700; }
 .delaydays{ color: #000000; font-weight: 700; }
</style>
<meta charset="ISO-8859-1">
<title><%=committeescheduleeditdata[8]!=null?StringEscapeUtils.escapeHtml4(committeescheduleeditdata[8].toString()): " - "%> Minutes View</title>
</head>
<body>
	<%if(flagforView==null) { %>
		<div align="center" style="text-decoration: underline">Annexure - A</div>	
	<table style="width: 950px; margin-top:5px;font-size: 16px; border-collapse: collapse; margin-left: 8px;">
						<tr>
							<th colspan="8" style="text-align: left; font-weight: 700;">Status of major sub system and sub projects</th>
						</tr>
					</table>	
					<br>
							<table style=" margin-left: 8px; <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px; border-collapse: collapse;border: 1px solid black" >
						     <thead>
									
						     
						         		 <tr>
										 <th class="" style="border:1px solid black;width: 30px !important; ">MS</th>
										 <th class="" style="border:1px solid black;width: 50px !important; padding:8px;">L</th>
										 <th class="" style="border:1px solid black;width:600px; ">System/ Subsystem/ Activities</th>
										 <th class="" style="border:1px solid black;width:120px; ">  PDC</th>
										 <th class="" style="border:1px solid black;width:100px; "> Progress</th>
<!-- 										 <th class="std" style="border: 1px solid black;max-width:70px; "> Status</th>
 -->										 <th class="" style="border: 1px solid black;width:300px; "> Remarks</th> 
										 
									</tr>
								</thead>
		
								<tbody>
									<% if(MilestoneDetails6 !=null){ if( MilestoneDetails6.size()>0){ 
									long milcount1=1;
									int milcountA=1;
									int milcountB=1;
									int milcountC=1;
									int milcountD=1;
									int milcountE=1;%>
									<%for(Object[] obj:MilestoneDetails6){
										
										if(Integer.parseInt(obj[21].toString())<= Integer.parseInt(levelid) ){
										%>
										<tr>
											<td class=""  style=" border: 1px solid black;text-align: center;">M<%=obj[0]!=null?StringEscapeUtils.escapeHtml4(obj[0].toString()): " - " %></td>
											<td class=""  style=" border: 1px solid black;text-align: center;" >
												<%
												
												if(obj[21].toString().equals("0")) { %>
													&nbsp;&nbsp;&nbsp;
												<%	milcountA=1;
													milcountB=1;
													milcountC=1;
													milcountD=1;
													milcountE=1;
												}else if(obj[21].toString().equals("1")) { 
												for(Map.Entry<Integer,String>entry:treeMapLevOne.entrySet()){
													if(entry.getKey().toString().equalsIgnoreCase(obj[2].toString())){%>
														<%=entry.getValue()!=null?StringEscapeUtils.escapeHtml4(entry.getValue()): " - " %>
												<%}}
												%>
												
												<% 
												}else if(obj[21].toString().equals("2")) { 
													for(Map.Entry<Integer,String>entry:treeMapLevTwo.entrySet()){
														if(entry.getKey().toString().equalsIgnoreCase(obj[3].toString())){%>
															<%=entry.getValue()!=null?StringEscapeUtils.escapeHtml4(entry.getValue()): " - " %>
													<%}}
												
												
												%>
													
												<%
												}else if(obj[21].toString().equals("3")) { %>
													C-<%=milcountC %>
												<%milcountC+=1;
												milcountD=1;
												milcountE=1;
												}else if(obj[21].toString().equals("4")) { %>
													D-<%=milcountD %>
												<%
												milcountD+=1;
												milcountE=1;
												}else if(obj[21].toString().equals("5")) { %>
													E-<%=milcountE %>
												<%milcountE++;
												} %>
											</td>

											<td class=""  style=" border: 1px solid black;text-align: left; <%if(obj[21].toString().equals("0")) {%>font-weight: bold;<%}%>">
												<%if(obj[21].toString().equals("0")) {%>
													<%=obj[10]!=null?StringEscapeUtils.escapeHtml4(obj[10].toString()): " - " %>
												<%}else if(obj[21].toString().equals("1")) { %>
													&nbsp;&nbsp;<%=obj[11]!=null?StringEscapeUtils.escapeHtml4(obj[11].toString()): " - " %>
												<%}else if(obj[21].toString().equals("2")) { %>
													&nbsp;&nbsp;<%=obj[12]!=null?StringEscapeUtils.escapeHtml4(obj[12].toString()): " - " %>
												<%}else if(obj[21].toString().equals("3")) { %>
													&nbsp;&nbsp;<%=obj[13]!=null?StringEscapeUtils.escapeHtml4(obj[13].toString()): " - " %>
												<%}else if(obj[21].toString().equals("4")) { %>
													&nbsp;&nbsp;<%=obj[14]!=null?StringEscapeUtils.escapeHtml4(obj[14].toString()): " - " %>
												<%}else if(obj[21].toString().equals("5")) { %>
													&nbsp;&nbsp;<%=obj[15]!=null?StringEscapeUtils.escapeHtml4(obj[15].toString()): " - " %>
												<%} %>
											</td>
											<td class=""  style=" border: 1px solid black;text-align: center;">
												<%=obj[9]!=null?fc.sdfTordf(obj[9].toString()):"-" %>
												<%if(obj[8]!=null && obj[9]!=null && !LocalDate.parse(obj[8].toString()).isEqual(LocalDate.parse(obj[9].toString())) ) {%>
													<br><%=obj[8]!=null?fc.sdfTordf(obj[8].toString()): " - "  %>
												<%} %>
											</td>											<td class=""  style=" border: 1px solid black;text-align: center;"><%=obj[17]!=null?StringEscapeUtils.escapeHtml4(obj[17].toString()): " - " %>%</td>											
											<td class=""  style=" border: 1px solid black;text-align: left;"><%if(obj[23]!=null){%><%=StringEscapeUtils.escapeHtml4(obj[23].toString())%><%} %></td>
										</tr>
									<%milcount1++;}} %>
								<%} else{ %>
								<tr><td class="" colspan="8" style="border: 1px solid black; text-align: center;" > No SubSystems</td></tr>
								<%}}else{ %>
									<tr><td class="" colspan="8" style="border: 1px solid black; text-align: center;" > No SubSystems</td></tr>
								<%} %>

						</tbody>
					</table>
	
	
	
	 <h1 class="break"></h1> 
	
			<div  align="center" style="text-decoration: underline">Annexure - B</div>		
				<table style=" margin-left: 8px; width: 950px; margin-top:5px;font-size: 16px; border-collapse: collapse;" >
						<tr>
							<th colspan="10" style="text-align: left; font-weight: 700;">Details of procurements items envisaged in the projects along with status</th>
						</tr>
					</table>	
<% if(isDlrl){
		// controller: List<List<Object[]>> procurementDetails, List<Object[]> pftsStatusList
		List<Object[]> procurementDetails = (List<Object[]>) request.getAttribute("procurementDetails");
		List<Object[]> pftsStatusList = (List<Object[]>) request.getAttribute("pftsStatusList");
%>
	<div class="dlrl-title">(a) Details of Procurement Plan (Major Items)</div>
	<table class="dlrl-table dlrl-small">
		<thead>
			<tr>
				<th style="width: 4%;">S.No</th>
				<th style="width: 18%;">Name of item</th>
				<th style="width: 7%;">Cost</th>
				<th style="width: 7%;">Type of Tender</th>
				<th style="width: 8%;">Demand Initiation date</th>
				<th style="width: 8%;">Approval date</th>
				<th style="width: 8%;">RFP floated on</th>
				<th style="width: 8%;">TEC conducted</th>
				<th style="width: 8%;">TPC conducted</th>
				<th style="width: 8%;">Supply order placed</th>
				<th style="width: 8%;">Delivery/ Inspection (ATP)</th>
				<th style="width: 8%;">Current status / Remarks</th>
			</tr>
		</thead>
		<tbody>
		<%	int itemNo = 0;
			// column order: demand date, approval, RFP, TEC, TPC, supply order, delivery
			int[] dateCols = {1, 4, 1, 5, 6, 7, 9};
			if(procurementDetails != null){
				for(Object[] obj : procurementDetails){ %>
			<tr>
				<td style="text-align: center;"><%=++itemNo%></td>
				<td><%=dlrlText(obj,3)%></td>
				<td style="text-align: right;"><%=dlrlText(obj,2)%></td>
				<td style="text-align: center;">-</td>
				<% for(int col : dateCols){ %><td style="text-align: center;"><%=StringEscapeUtils.escapeHtml4(dlrlDate(obj,col,sdf1,sdf))%></td><% } %>
				<td><%=dlrlText(obj,11)%></td>
			</tr>
		<%	}	}
			if(itemNo == 0){ %>
			<tr><td colspan="12" style="text-align: center;">No Records Available</td></tr>
		<% } %>
		</tbody>
	</table>

	<div class="dlrl-title">(b) Procurement Status <span class="currency">(In &#8377; Lakhs)</span></div>
	<% if(pftsStatusList == null || pftsStatusList.isEmpty()){ %>
		<table class="dlrl-table"><tr><td style="text-align: center;">No Records Available</td></tr></table>
	<% } else {
			int stages = pftsStatusList.size();
			List<Object[]> procurementList = new ArrayList<>();
			if(procurementOnDemand != null) procurementList.addAll(procurementOnDemand);
			if(procurementOnSanction != null) procurementList.addAll(procurementOnSanction);
	%>
	<table class="dlrl-table dlrl-small">
		<thead>
			<tr>
				<th style="width: 30px;">SN</th>
				<th style="width: 250px;">Item Name</th>
				<th style="width: 100px;">Est/SO Cost<br><span class="currency">(In &#8377; Lakhs)</span></th>
				<% for(int i=0; i<=stages; i++){ %><th><%=i%></th><% } %>
			</tr>
		</thead>
		<tbody>
		<%	int psn = 0;
			for(Object[] proc : procurementList){
				String itemName = dlrlCell(proc,8);
				if(itemName.length() > 50) itemName = itemName.substring(0,50) + " ...";
				int fileStatus = -1;
				try { fileStatus = Integer.parseInt(dlrlCell(proc,13)); } catch (Exception e) { fileStatus = -1; }
		%>
			<tr>
				<td style="text-align: center;"><%=++psn%></td>
				<td><%=StringEscapeUtils.escapeHtml4(itemName)%></td>
				<td style="text-align: right;"><%=dlrlText(proc, "S".equalsIgnoreCase(dlrlCell(proc,9)) ? 6 : 5)%></td>
				<td style="<%if(fileStatus >= 0){%>background-color: green;<%}%>"></td>
				<% for(int stage=1; stage<=stages; stage++){ %>
					<td style="text-align: center;color: white;<%if(stage <= fileStatus){%>background-color: green;<%}%>"><%= stage == fileStatus ? "*" : "" %></td>
				<% } %>
			</tr>
		<%	}
			if(envisagedDemandlist != null){
				for(Object[] envi : envisagedDemandlist){ %>
			<tr>
				<td style="text-align: center;"><%=++psn%></td>
				<td><%=dlrlText(envi,3)%></td>
				<td style="text-align: right;"><%=dlrlText(envi,2)%></td>
				<td style="background-color: #F96E16;text-align: center;">*</td>
				<% for(int stage=1; stage<=stages; stage++){ %><td></td><% } %>
			</tr>
		<%	}	}
			if(psn == 0){ %>
			<tr><td colspan="<%=stages+4%>" style="text-align: center;">Nil</td></tr>
		<% } %>
		</tbody>
	</table>
	<%	// stage legend, in 4 columns
		List<Object[]> legendList = new ArrayList<>(pftsStatusList);
		legendList.add(0, new Object[]{"0","","Demand to be Initiated."});
		int rowsPerColumn = (int) Math.ceil(legendList.size() / 4.0);
	%>
	<table class="dlrl-table dlrl-small">
		<colgroup><% for(int c=0;c<4;c++){ %><col style="width: 4%;"><col style="width: 21%;"><% } %></colgroup>
		<% for(int r=0; r<rowsPerColumn; r++){ %>
		<tr>
			<% for(int c=0; c<4; c++){
					int index = c * rowsPerColumn + r;
					Object[] status = index < legendList.size() ? legendList.get(index) : null;
			%>
			<td><%= status != null ? dlrlText(status,0) : "" %></td>
			<td><%= status != null ? dlrlText(status,2) : "" %></td>
			<% } %>
		</tr>
		<% } %>
	</table>
	<% } %>
<% } else { %>
							<table style=" margin-left: 8px; <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px; border-collapse: collapse;border: 1px solid black" >
										<thead>
										<tr>
											<th colspan="11" style="text-align: right;"> <span class="currency" >(In &#8377; Lakhs)</span></th>
										</tr>
										 <tr>
										 	<th colspan="11" class="std">Demand Details ( > &#8377; <% if (projectdatadetails != null && projectdatadetails[13] != null) { %>
													<%=StringEscapeUtils.escapeHtml4(projectdatadetails[13].toString()).replaceAll("\\.\\d+$", "")%> ) <% } else { %> - )<% } %>
												
											</th>
										</tr>
										</thead>
										
										<tr>
											<th class="std" style="border: 1px solid black;width: 30px !important;">SN</th>
											<th class="std" style="border: 1px solid black;max-width:90px;">Demand No <br> Demand Date</th>
<!-- 											<th class="std" style="border: 1px solid black;max-width:90px; ">Demand Date</th>
 -->											<th class="std" colspan="4" style="border: 1px solid black;max-width: 150px;"> Nomenclature</th>
											<th class="std" style="border: 1px solid black;max-width:90px;"> Est. Cost</th>
											<th class="std" style="border: 1px solid black;max-width:80px; "> Status</th>
											<th class="std" colspan="3" style="border: 1px solid black;max-width:200px;">Remarks</th>
										</tr>
										    <% int k=0;
										    if(procurementOnDemand!=null &&  procurementOnDemand.size()>0){
										    Double estcost=0.0;
										    Double socost=0.0;
										    for(Object[] obj : procurementOnDemand){ 
										    	k++; %>
											<tr>
												<td class="std"  style=" border: 1px solid black;"><%=k%></td>
												<td class="std"  style=" border: 1px solid black;"><%=obj[1]!=null?StringEscapeUtils.escapeHtml4(obj[1].toString()): " - "%><br><%=obj[3]!=null?sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[3].toString()))):" - "%></td>
<%-- 												<td class="std"  style=" border: 1px solid black;"><%=sdf.format(sdf1.parse(obj[3].toString()))%></td>
 --%>												<td class="std" colspan="4" ><%=obj[8]!=null?StringEscapeUtils.escapeHtml4(obj[8].toString()): " - "%></td>
												<td class="std" style=" text-align:right;"> <%=obj[5]!=null?format.format(new BigDecimal(StringEscapeUtils.escapeHtml4(obj[5].toString()))).substring(1):" - "%></td>
												<td class="std"  style=" border: 1px solid black;"> <%=obj[10]!=null?StringEscapeUtils.escapeHtml4(obj[10].toString()): " - "%> </td>
												<td class="std" colspan="3" style=" border: 1px solid black; overflow-wrap: break-word; word-wrap: break-word; white-space: normal; "><%=obj[11]!=null?StringEscapeUtils.escapeHtml4(obj[11].toString()): " - "%> </td>		
											</tr>		
											<%
											estcost += Double.parseDouble(obj[5].toString());
										    }%>
										    
										    <tr>
										    	<td class="std" colspan="8" style="text-align: right;"><b>Total</b></td>
										    	<td class="std" style="text-align: right;"><b><%=estcost!=null?df.format(estcost):" - "%></b></td>
										    	
										    	<td class="std" colspan="2" style="text-align: right;"></td>

										    </tr>
										    
										    
										    <% }else{%>											
												<tr><td colspan="11" style="border: 1px solid black;text-align: center;" class="std" >Nil </td></tr>
											<%} %>
											<!-- ********************************Future Demand Start *********************************** -->
											<tr>
											<th class="std" colspan="11" style="border: 1px solid black"><span class="mainsubtitle">Future Demand</span></th>
											</tr>
											<tr>
												 <th class="std" style="border: 1px solid black;width: 15px !important;text-align: center;">SN</th>
													 <th class="std"  colspan="4" style="border: 1px solid black;;width: 295px;"> Nomenclature</th>
													 <th class="std" style="border: 1px solid black;width: 80px;"> Est. Cost-Lakh &#8377;</th>
													 <th class="std" style="border: 1px solid black;max-width:50px; "> Status</th>
													 <th class="std" colspan="4" style="border: 1px solid black;max-width: 310px;">Remarks</th>
											</tr>
										
										    			    <% int a=0;
										    if(envisagedDemandlist!=null &&  envisagedDemandlist.size()>0){
										    Double estcost=0.0;
										    Double socost=0.0;
										    for(Object[] obj : envisagedDemandlist){ 
										    	a++; %>
											<tr>
												<td class="std"  style=" border: 1px solid black;"><%=a%></td>
												<td class="std" colspan="4" style="border: 1px solid black;" ><%=obj[3]!=null?StringEscapeUtils.escapeHtml4(obj[3].toString()): " - "%></td>
												<td class="std" style="border: 1px solid black; text-align:right;"> <%=obj[2]!=null?format.format(new BigDecimal(StringEscapeUtils.escapeHtml4(obj[2].toString()))).substring(1):" - " %></td>
												<td class="std"  style=" border: 1px solid black;"> <%=obj[6]!=null?StringEscapeUtils.escapeHtml4(obj[6].toString()): " - "%> </td>
												<td class="std" colspan="4" style="border: 1px solid black;"><%=obj[4]!=null?StringEscapeUtils.escapeHtml4(obj[4].toString()): " - "%> </td>		
											</tr>		
											<%
												estcost += Double.parseDouble(obj[2].toString());
										    }%>
										    
										    <tr>
										    	<td  class="std"colspan="7" style="border: 1px solid black;text-align: right;"><b>Total</b></td>
										    	<td class="std" style="border: 1px solid black;text-align: right;" colspan="4"><b><%=estcost!=null?df.format(estcost):" - "%></b></td>
										    </tr>
										    
										    
										    <% }else{%>											
												<tr><td colspan="11" style="border: 1px solid black;text-align: center;" class="std" >Nil </td></tr>
											<%} %>
											
									<!-- ********************************Future Demand End *********************************** -->
											
											 <tr >
											 
												<th  class="std"  colspan="8">Orders Placed ( > &#8377; <% if (projectdatadetails != null && projectdatadetails[13] != null) { %>
													<%=StringEscapeUtils.escapeHtml4(projectdatadetails[13].toString()).replaceAll("\\.\\d+$", "")%> ) <% } else { %> - )<% } %>
												</th>
											 </tr>
										
										  	 <tr>	
										  	 	 <th class="std" rowspan="1" style="border: 1px solid black;width: 30px !important;">SN</th>
										  	 	 <th class="std" style="border: 1px solid black;width:150px;">Demand No <br>Demand  Date</th>
										  	 	<!--  <th class="std" style="border: 1px solid black;" >Demand  Date</th> -->
												 <th class="std" colspan="2" style="border: 1px solid black;"> Nomenclature</th>
												  	<th class="std"  style=" border: 1px solid black;width: 150px;">Supply Order No <br> Order Date</th>
												  <th class="std"  colspan="1" style="border: 1px solid black;width:100px">SO Cost-Lakh &#8377;</th>
												<!--  <th class="std" style="border: 1px solid black;max-width:90px;	">DP Date</th> -->
												  <th class="std" style="border: 1px solid black;width:100px;">DP Date  <br>Rev DP</th>
												 <th class="std" colspan="2" style="border: 1px solid black;width: 200px;">Vendor Name</th>
												  <th class="std" style="border: 1px solid black;max-width:80px; "> Status</th>											 
												 <th class="std"  colspan="1" style="border: 1px solid black;width:100px">Remarks &#8377;</th>
												</tr>
											
											
											<%if(procurementOnSanction!=null && procurementOnSanction.size()>0){ 
												  int rowk=0;
										    	  Double estcost=0.0;
												  Double socost=0.0;
												  String demand="";
												  List<Object[]> list = new ArrayList<>();
												  for(Object[] obj:procurementOnSanction){ 
													if(obj[2]!=null){
														if(!obj[1].toString().equalsIgnoreCase(demand)){
															rowk++;
											  	 		 	 list = procurementOnSanction.stream().filter(e-> e[0].toString().equalsIgnoreCase(obj[0].toString())).collect(Collectors.toList());
														}
													}
													  
											%>
					<tr>
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> style="border: 1px solid black;border-bottom:none;"<%} else{ %> style="border: 1px solid black;border-bottom:none;border-top:none;"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=rowk %>
					<%} %>
					</td>
					<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> style="border: 1px solid black;border-bottom:none;"<%} else{ %> style="border: 1px solid black;border-bottom:none;border-top:none;"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %><%if(obj[1]!=null) {%> <%=obj[1]!=null?StringEscapeUtils.escapeHtml4(obj[1].toString()): " - "%><% }else{ %>-<%} %><br>
					<%=obj[3]!=null?sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[3].toString()))):" - "%>
					<%} %>
					</td>
					<td colspan="2" <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> style="border: 1px solid black;border-bottom:none;"<%} else{ %> style="border: 1px solid black;border-bottom:none;border-top:none;"<%} %>>
					<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=obj[8]!=null?StringEscapeUtils.escapeHtml4(obj[8].toString()): " - "%>
					<%} %>
					</td>
						<td style="border: 1px solid black;text-align: center;">
						<% if(obj[2]!=null){%> <%=StringEscapeUtils.escapeHtml4(obj[2].toString())%> <%}else{ %>-<%} %> <br>
						<%if(obj[14]!=null){%> <%=sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[14].toString())))%> <%}else{ %> - <%} %>
					</td>
						<td style="border: 1px solid black;text-align: right"><%if(obj[6]!=null){%> <%=format.format(new BigDecimal(StringEscapeUtils.escapeHtml4(obj[6].toString()))).substring(1)%> <%} else{ %> - <%} %></td>
					<td style="border: 1px solid black;">
					<%if(obj[4]!=null){%> <%=sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[4].toString())))%> <%}else{ %> - <%} %>
					<br>
					<%if(obj[7]!=null){if(!obj[7].toString().equals("null")){%> <%=sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[7].toString())))%><%}}else{ %>-<%} %></td>
						
						<td colspan="2" style="border: 1px solid black;"><%=obj[12]!=null?StringEscapeUtils.escapeHtml4(obj[12].toString()): " - " %> </td>
						<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> style="border: 1px solid black;border-bottom:none;"<%} else{ %> style="border: 1px solid black;border-bottom:none;border-top:none;"<%} %>>
						<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=obj[10]!=null?StringEscapeUtils.escapeHtml4(obj[10].toString()): " - "%>
					<%} %>
					
					</td>
					
					
						<td <%if(!obj[1].toString().equalsIgnoreCase(demand)){ %> style="border: 1px solid black;border-bottom:none;"<%} else{ %> style="border: 1px solid black;border-bottom:none;border-top:none;"<%} %>>
						<%if(!obj[1].toString().equalsIgnoreCase(demand)){ %>
					<%=obj[11]!=null?StringEscapeUtils.escapeHtml4(obj[11].toString()): " - "%>
					<%} %>
					
					</td>
					</tr>
											<%
											demand = obj[1].toString();
											Double value = 0.00;
								  	 		if(obj[6]!=null){
								  	 			value=Double.parseDouble(obj[6].toString());
								  	 		}
								  	 		
								  	 		estcost += Double.parseDouble(obj[5].toString());
								  	 		socost +=  value;
											}
											%>
											
												<tr>
										    	<td colspan="5" class="std" style="text-align: right;border: 1px solid black;"><b>Total</b></td>
										    	<td colspan="1" class="std" style="text-align: right;border: 1px solid black;"><b><%=socost!=null?df.format(socost):" - "%></b></td>
										    	<td colspan="5" class="std" style="text-align: right;border: 1px solid black;"><b></b></td>
										   		 </tr>	
										 <% }else{%>
											
												<tr><td colspan="8" style="border: 1px solid black;" class="std"  style="text-align: center;">Nil </td></tr>
											<%} %>
									</table> 
							<table style=" margin-left: 8px; <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px; border-collapse: collapse;border: 1px solid black" >
										<thead>
											 <tr >
												 <th class="std" colspan="8" ><span class="mainsubtitle">Total Summary of Procurement</span></th>
											 </tr>
										 </thead>
									       <tr>
												<th class="std" style="max-width: 150px;border: 1px solid black;">No. of Demand</th>
												<th class="std" style="max-width: 150px;border: 1px solid black;">Est. Cost</th>
												<th class="std" style="max-width: 150px;border: 1px solid black;">No. of Orders</th>
												<th class="std" style="max-width: 150px;border: 1px solid black;">SO Cost</th>
												<th class="std" style="max-width: 150px;border: 1px solid black;">Expenditure</th>
											</tr>
									<%if(totalprocurementdetails!=null && totalprocurementdetails.size()>0){ 
										 for(TotalDemand obj:totalprocurementdetails){
											 if(obj.getProjectId().equalsIgnoreCase(projectid)){
										 %>
										   <tr>
										      <td class="std" style="text-align: center;border: 1px solid black;"><%=obj.getDemandCount()!=null?StringEscapeUtils.escapeHtml4(obj.getDemandCount()): " - " %></td>
										      <td class="std" style="text-align: center;border: 1px solid black;"><%=obj.getEstimatedCost()!=null?StringEscapeUtils.escapeHtml4(obj.getEstimatedCost()): " - " %></td>
										      <td class="std" style="text-align: center;border: 1px solid black;"><%=obj.getSupplyOrderCount()!=null?StringEscapeUtils.escapeHtml4(obj.getSupplyOrderCount()): " - "%></td>
										      <td class="std" style="text-align: center;border: 1px solid black;"><%=obj.getTotalOrderCost()!=null?StringEscapeUtils.escapeHtml4(obj.getTotalOrderCost()): " - " %></td>
										      <td class="std" style="text-align: center;border: 1px solid black;"><%=obj.getTotalExpenditure()!=null?StringEscapeUtils.escapeHtml4(obj.getTotalExpenditure()): " - "%></td>
										   </tr>
										   <%}}}else{%>
										   <tr>
										      <td class="std" colspan="5" style="text-align: center;border: 1px solid black;">IBAS Server Could Not Be Connected</td>
										   </tr>
										   <%} %>
									</table>	
<% } /* end of Annexure B */ %>
						<h1 class="break"></h1>
						
											<div align="center" style="text-decoration: underline">Annexure - C</div>		
					<table style="  <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px;margin-left:8px;margin-bottom:8px; border-collapse: collapse;" >
						<tr>
							<th colspan="8" style="text-align: left; font-weight: 700;"><br>Financial Status presented during the review</th>
						</tr>
						<tr >
							<td colspan="8" align="right">(Amount in Crores)</td>
						</tr>
					</table>										
<% if(isDlrl){
		// controller: List<List<ProjectExpenditureHead>> expenditureHeads, one list per project

		List<?> expenditureHeads = (List<?>) request.getAttribute("expenditureHeads");
		List<Object> headGroups = new ArrayList<Object>();
		if(expenditureHeads != null && !expenditureHeads.isEmpty() && expenditureHeads.get(0) instanceof List) headGroups.addAll(expenditureHeads);
		else headGroups.add(expenditureHeads);
		int headTables = headGroups.size();

		String[] amountFields = {"sanctioned", "expenditure", "commitment", "inPipeline", "balance"};
		for(int z=0; z<headTables; z++){
			List<?> headRows = expenditureHeads != null && z < expenditureHeads.size() ? (List<?>) expenditureHeads : null;
			boolean uploaded = false;   // becomes true when any amount is present; the TOTAL row stays blank otherwise
			BigDecimal[] totals = new BigDecimal[amountFields.length];
			Arrays.fill(totals, new BigDecimal("0.00"));
%>
	<% if(headTables > 1 && ProjectDetail != null && z < ProjectDetail.size()){ %>
		<div class="dlrl-title">Project : <%=dlrlText(ProjectDetail.get(z),1)%><% if(z > 0){ %> (SUB)<% } %></div>
	<% } %>
	<table class="dlrl-table">
		<thead>
			<tr>
				<th rowspan="3" style="width: 17%;">Minor Head</th>
				<th rowspan="2" style="width: 28%;">Major Head 4076 &#8211; Capital<br>Sub Major Head &#8211; 05</th>
				<th style="width: 11%;">Sanctioned</th>
				<th style="width: 11%;">Expenditure</th>
				<th style="width: 11%;">Commitment</th>
				<th style="width: 11%;">In-Pipeline</th>
				<th style="width: 11%;">Balance</th>
			</tr>
			<tr><th colspan="5">(&#8377; in Cr)</th></tr>
			<tr>
				<th>Heads of Expenditure</th>
				<th>Total (FE)</th><th>Total (FE)</th><th>Total (FE)</th><th>Total (FE)</th><th>Total (FE)</th>
			</tr>
		</thead>
		<tbody>
		<% if(headRows == null || headRows.isEmpty()){ %>
			<tr><td colspan="7" style="text-align: center;">No data found</td></tr>
		<% } else {
				for(int r=0; r<headRows.size(); r++){
					Object row = headRows.get(r);
					String minorHead = Objects.toString(dlrlField(row, "minorHead"), "");
					boolean firstOfGroup = r==0 || !minorHead.equals(Objects.toString(dlrlField(headRows.get(r-1), "minorHead"), ""));
					int groupSize = 1;
					while(firstOfGroup && r+groupSize < headRows.size()
							&& minorHead.equals(Objects.toString(dlrlField(headRows.get(r+groupSize), "minorHead"), ""))) groupSize++;
		%>
			<tr>
				<% if(firstOfGroup){ %><td rowspan="<%=groupSize%>" style="white-space: pre-line;"><%=StringEscapeUtils.escapeHtml4(minorHead)%></td><% } %>
				<td><%=StringEscapeUtils.escapeHtml4(Objects.toString(dlrlField(row, "headName"), ""))%></td>
				<% for(int f=0; f<amountFields.length; f++){
						Object value = dlrlField(row, amountFields[f]);
						String shown = "";
						if(value != null && !value.toString().trim().isEmpty()){
							uploaded = true;
							BigDecimal amount = new BigDecimal(value.toString()).setScale(2, java.math.RoundingMode.HALF_UP);
							totals[f] = totals[f].add(amount);
							shown = amount.toPlainString();
						}
				%>
				<td style="text-align: right;"><%=shown%></td>
				<% } %>
			</tr>
		<%  } %>
			<tr>
				<td colspan="2" style="text-align: right;"><b>TOTAL</b></td>
				<% for(BigDecimal total : totals){ %><td style="text-align: right;"><b><%= uploaded ? total.toPlainString() : "" %></b></td><% } %>
			</tr>
		<% } %>
		</tbody>
	</table>
<%	} %>
<% } else { %>
					<% 
					    double totSanctionCost=0,totReSanctionCost=0,totFESanctionCost=0;
						double totExpenditure=0,totREExpenditure=0,totFEExpenditure=0;
						double totCommitment=0,totRECommitment=0,totFECommitment=0,totalDIPL=0,totalREDIPL=0,totalFEDIPL=0;
						double totBalance=0,totReBalance=0,totFeBalance=0,btotalRe=0,btotalFe=0;
						
						%>
					<%if(Long.parseLong(projectid) >0 ) { %>
							
							<table style=" <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px; border-collapse: collapse;border: 1px solid black;margin-left:8px" >
								    <thead>
								        <tr>
								           	<td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Head</b></td>
								           	<td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Sanction</b></td>
									         <td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Expenditure</b></td>
									        <td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Out Commitment</b> </td>
								            <td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Balance</b></td>
									        <td class="std" colspan="2" align="center" style="border:1px solid black;"><b>DIPL</b></td>
								            <td class="std" colspan="2" align="center" style="border:1px solid black;"><b>Notional Balance</b></td>
								        </tr>
									    <tr>
											<th class="std" style="border:1px solid black;">SN</th>
										    <th class="std" style="border:1px solid black;">Head</th>
										    <th class="std" style="border:1px solid black;">RE</th>
										    <th class="std" style="border:1px solid black;">FE</th>
										    <th class="std" style="border:1px solid black;">RE</th>
										    <th class="std" style="border:1px solid black;">FE</th>
									        <th class="std" style="border:1px solid black;">RE</th>
									        <th class="std" style="border:1px solid black;">FE</th>
								            <th class="std" style="border:1px solid black;">RE</th>
										    <th class="std" style="border:1px solid black;">FE</th>
										    <th class="std" style="border:1px solid black;">RE</th>
										    <th class="std" style="border:1px solid black;">FE</th>
										    <th class="std" style="border:1px solid black;">RE</th>
										    <th class="std" style="border:1px solid black;">FE</th>
								        </tr>
									</thead>
									<% if(projectFinancialDetails!=null && projectFinancialDetails.size() > 0) { %>
									<tbody>
										<% int counts=1;
										for(ProjectFinancialDetails projectFinancialDetail:projectFinancialDetails){    %>
									 
									    	<tr>
												<td class="std"  align="center" style="border:1px solid black;"><%=counts++ %></td>
												<td class="std"  style=" border: 1px solid black;text-align: left;border:1px solid black;"><%=projectFinancialDetail.getBudgetHeadDescription()!=null?StringEscapeUtils.escapeHtml4(projectFinancialDetail.getBudgetHeadDescription()): " - "%></td>
												<td class="std"  align="right" style="text-align: right; border:1px solid black;"><%=projectFinancialDetail.getReSanction()!=null?df.format(projectFinancialDetail.getReSanction()):" - " %></td>
												<%totReSanctionCost+=(projectFinancialDetail.getReSanction());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeSanction()!=null?df.format(projectFinancialDetail.getFeSanction()):" - "%></td>
												<%totFESanctionCost+=(projectFinancialDetail.getFeSanction());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getReExpenditure()!=null?df.format(projectFinancialDetail.getReExpenditure()):" - " %></td>
												<%totREExpenditure+=(projectFinancialDetail.getReExpenditure());%>
												    <td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeExpenditure()!=null?df.format(projectFinancialDetail.getFeExpenditure()):" - "%></td>
												<%totFEExpenditure+=(projectFinancialDetail.getFeExpenditure());%>
												    <td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getReOutCommitment()!=null?df.format(projectFinancialDetail.getReOutCommitment()):" - "%></td>
												<%totRECommitment+=(projectFinancialDetail.getReOutCommitment());%>
												    <td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeOutCommitment()!=null?df.format(projectFinancialDetail.getFeOutCommitment()):" - "%></td>
												<%totFECommitment+=(projectFinancialDetail.getFeOutCommitment());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getReBalance()!=null && projectFinancialDetail.getReDipl()!=null?df.format(projectFinancialDetail.getReBalance()+projectFinancialDetail.getReDipl()):" - "%></td>
												<%btotalRe+=(projectFinancialDetail.getReBalance()+projectFinancialDetail.getReDipl());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeBalance()!=null && projectFinancialDetail.getFeDipl()!=null?df.format(projectFinancialDetail.getFeBalance()+projectFinancialDetail.getFeDipl()):" - "%></td>
												<%btotalFe+=(projectFinancialDetail.getFeBalance()+projectFinancialDetail.getFeDipl());%>
													 <td class="std"  align="right"style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getReDipl()!=null?df.format(projectFinancialDetail.getReDipl()):" - "%></td>
												<%totalREDIPL+=(projectFinancialDetail.getReDipl());%>
													 <td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeDipl()!=null?df.format(projectFinancialDetail.getFeDipl()):" - "%></td>
												<%totalFEDIPL+=(projectFinancialDetail.getFeDipl());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getReBalance()!=null?df.format(projectFinancialDetail.getReBalance()):" - "%></td>
												<%totReBalance+=(projectFinancialDetail.getReBalance());%>
													<td class="std"  align="right" style="text-align: right;border:1px solid black;"><%=projectFinancialDetail.getFeBalance()!=null?df.format(projectFinancialDetail.getFeBalance()):" - "%></td>
												<%totFeBalance+=(projectFinancialDetail.getFeBalance());%>
											</tr>
										<%} %>
																
											<tr>
												<td class="std"  colspan="2"><b>Total</b></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totReSanctionCost)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totFESanctionCost)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totREExpenditure)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totFEExpenditure)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totRECommitment)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totFECommitment)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(btotalRe)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(btotalFe)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totalREDIPL)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totalFEDIPL)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totReBalance)%></td>
												<td class="std"  align="right" style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totFeBalance)%></td>
											</tr>
											<tr>
												<td class="std"  colspan="2"><b>GrandTotal</b></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totReSanctionCost+totFESanctionCost)%></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totREExpenditure+totFEExpenditure)%></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totRECommitment+totFECommitment)%></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(btotalRe+btotalFe)%></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totalREDIPL+totalFEDIPL)%></td>
												<td class="std"  colspan="2"  style="text-align: right;font-weight: bold;border:1px solid black;"><%=df.format(totReBalance+totFeBalance)%></td>
											</tr>
										</tbody>        
										<%}else{ int z= 0;%>
										<%-- <% char fch='a'; for (int z = 0; z < projectidlist.size(); z++) {%> --%>

									     <tbody id="tbody<%=ProjectDetail!=null ? ProjectDetail.get(z)[0].toString() : "1"%>">
									     <%int count=0;
									     if(overallfinance!=null && overallfinance.size()>0 && overallfinance.get(z)!=null && overallfinance.get(z).size()>0)  {
									    	for(Object[]obj:overallfinance.get(z)){ 
									    	 %>
									    	 <tr>
									   <td 	align="center"class="bp-74" style="border:1px solid black;padding:5px;"><%=++count %></td>
										<td class="text-justify" style="border:1px solid black;padding:5px;"><b><%=obj[4].toString()%></b></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[5].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[6].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[7].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[8].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[9].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[10].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[11].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[12].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[13].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[14].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[15].toString()%></td>
										<td class="text-right" style="border:1px solid black;padding:5px;"><%=obj[16].toString()%></td>
										</tr>
									     <%}%>
									    	 	<tr>
												<td colspan="2"><b>Total</b></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[17].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[18].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[19].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[20].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[21].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[22].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[23].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[24].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[25].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[26].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[27].toString()%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=overallfinance.get(z).get(0)[28].toString()%></td>
											</tr>
									     	<tr>
												<td colspan="2" style="border:1px solid black;padding:5px;"><b>GrandTotal</b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[17].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[18].toString())%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[19].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[20].toString())%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[21].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[22].toString())%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[23].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[24].toString())%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[25].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[26].toString())%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=Double.parseDouble(overallfinance.get(z).get(0)[27].toString())  +Double.parseDouble(overallfinance.get(z).get(0)[28].toString())%></b></td>				     
									     	</tr>
									     <%}else{%> 
									     	<tr>
												<td colspan="2" style="border:1px solid black;padding:5px;"><b>Total</b></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totReSanctionCost)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totFESanctionCost)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totREExpenditure)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totFEExpenditure)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totRECommitment)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totFECommitment)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(btotalRe)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(btotalFe)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totalREDIPL)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totalFEDIPL)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totReBalance)%></td>
												<td align="right" class="text-right" style="border:1px solid black;padding:5px;"><%=df.format(totFeBalance)%></td>
											</tr>
											<tr>
												<td colspan="2" style="border:1px solid black;padding:5px;"><b>GrandTotal</b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(totReSanctionCost+totFESanctionCost)%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(totREExpenditure+totFEExpenditure)%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(totRECommitment+totFECommitment)%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(btotalRe+btotalFe)%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(totalREDIPL+totalFEDIPL)%></b></td>
												<td colspan="2" align="right" class="text-right" style="border:1px solid black;padding:5px;"><b><%=df.format(totReBalance+totFeBalance)%></b></td>
											</tr>
									     <%-- <% }%> --%>
									     </tbody>
									     <% }} %>
									</table>
														
							
					<% }else {  %>
						
						<table style=" <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ;font-size: 16px; border-collapse: collapse;margin-left:8px;" >
						<tr >
							<td colspan="8" style="border: 1px solid black;font-weight: bold"  align="center">No Data Available</td>
						</tr>
					</table>	
							  
					<% } %>
						
<% } /* end of Annexure C */ %>
						<h1 class="break"></h1>
											<div align="center" style="text-decoration: underline">Annexure - D</div>		
						<table style=" <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px; border-collapse: collapse; margin-left:8px">
						<tr>
							<th colspan="8" style="text-align: left; font-weight: 700;">Major milestones to be completed in next <%if("EB".equalsIgnoreCase(committeeshortname)){ %> 06 <%}else{ %> 03 <%} %> months along with the financial outlay.</th>
						</tr>
					</table>
<% if(isDlrl){
		Map<Integer,String> treeMapLevThree = (Map<Integer,String>) request.getAttribute("treeMapLevThree");
		Map<Integer,String> treeMapLevFour  = (Map<Integer,String>) request.getAttribute("treeMapLevFour");
		Map<Integer,String> treeMapLevFive  = (Map<Integer,String>) request.getAttribute("treeMapLevFive");
%>
	<table class="dlrl-table dlrl-small">
		<colgroup>
			<col style="width:3%;"><col style="width:3%;"><col style="width:3%;">
			<col style="width:13%;"><col style="width:7%;"><col style="width:7%;"><col style="width:6%;">
			<col style="width:8%;">
			<col style="width:7%;"><col style="width:6%;"><col style="width:6%;">
			<col style="width:7%;"><col style="width:9%;">
			<col style="width:4%;"><col style="width:5%;">
			<col style="width:6%;">
		</colgroup>
		<thead>
			<tr>
				<td colspan="16" style="border: 0">
					<p class="dlrl-legend">
						<span class="notassign">NA</span> : Not Assigned &nbsp;
						<span class="assigned">AA</span> : Activity Assigned &nbsp;
						<span class="ongoing">OG</span> : On Going &nbsp;
						<span class="delay">DO</span> : Delay - On Going &nbsp;
						<span class="ongoing">RC</span> : Review &amp; Close &nbsp;
						<span class="delay">FD</span> : Forwarded With Delay &nbsp;
						<span class="inactive">IA</span> : InActive &nbsp;
						<span class="delaydays">DD</span> : Delayed days
					</p>
				</td>
			</tr>
			<tr>
				<th rowspan="2">SN</th>
				<th rowspan="2">MS</th>
				<th rowspan="2">L</th>
				<th colspan="4">As per Project Proposal / SoC</th>
				<th rowspan="2">Responsibility</th>
				<th colspan="3">Actual Progress as on Date</th>
				<th colspan="2">Future Action Plan</th>
				<th colspan="2">Impact on Project PDC</th>
				<th rowspan="2">Remarks</th>
			</tr>
			<tr>
				<th>Technical Milestone</th>
				<th>Start Date</th>
				<th>Milestone Completion Date (PDC)</th>
				<th>Financial Outlay<br>(&#8377; in Cr.)</th>
				<th>Percentage Completion of Technical Milestone</th>
				<th>Status(DD)</th>
				<th>Financial Outlay<br>(&#8377; in Cr.)</th>
				<th>Expected Date of Completion</th>
				<th>Action Plan</th>
				<th>Yes/No</th>
				<th>Overall Delay in Months</th>
			</tr>
		</thead>
		<tbody>
		<%
			int serialNo = 1;
			List<Object[]> actionRows = ActionPlanSixMonths != null ? ActionPlanSixMonths : new ArrayList<Object[]>();
			for(Object[] obj : actionRows){
				int lvl = Integer.parseInt(obj[26].toString());
				if(lvl > Integer.parseInt(levelid)) continue;

				Object idObj = obj[lvl + 1];
				long milActId = idObj != null ? Long.parseLong(idObj.toString()) : 0;
				MilestoneActivityFutureProgress fp = milActId > 0 && futureMap != null ? futureMap.get(milActId) : null;

				int currentProgress = obj[16] != null ? Integer.parseInt(obj[16].toString()) : 0;
				int savedProgress   = (fp != null && fp.getProgress() != null) ? fp.getProgress().intValue() : currentProgress;
				int shownProgress   = Math.max(savedProgress, currentProgress);

				String shownRemarks = (fp != null && fp.getRemarks() != null) ? fp.getRemarks()
									: (obj[28] != null ? obj[28].toString() : "");
				String shownExpectedDate = currentProgress < 100 && fp != null && fp.getExpectedDate() != null
									? sdf.format(sdf1.parse(fp.getExpectedDate().toString())) : "-";
				String shownProposed = fp != null && fp.getProposedOutlay() != null ? fp.getProposedOutlay().stripTrailingZeros().toPlainString() : "-";
				String shownActual   = fp != null && fp.getActualOutlay() != null ? fp.getActualOutlay().stripTrailingZeros().toPlainString() : "-";
				String shownPlan     = currentProgress < 100 && fp != null && fp.getActionPlan() != null && !fp.getActionPlan().isEmpty()
									? StringEscapeUtils.escapeHtml4(fp.getActionPlan()) : "-";
				String shownImpact   = fp != null && fp.getPdcImpact() != null ? fp.getPdcImpact() : "";
				String impactText    = "Y".equals(shownImpact) ? "Yes" : "N".equals(shownImpact) ? "No" : "-";
				String delayText     = "Y".equals(shownImpact) && fp.getDelayMonths() != null ? fp.getDelayMonths().toString()
									: "N".equals(shownImpact) && currentProgress < 100 ? "Nil" : "-";

				Map<Integer,String> levelMap = lvl==1 ? treeMapLevOne : lvl==2 ? treeMapLevTwo : lvl==3 ? treeMapLevThree
											: lvl==4 ? treeMapLevFour : lvl==5 ? treeMapLevFive : null;
				String levelLabel = "";
				if(levelMap != null && idObj != null && levelMap.get(Integer.parseInt(idObj.toString())) != null){
					levelLabel = levelMap.get(Integer.parseInt(idObj.toString()));
				}

				LocalDate today = LocalDate.now();
				LocalDate endDate = LocalDate.parse(obj[8].toString());
				LocalDate orgEndDate = LocalDate.parse(obj[29].toString());
				LocalDate completionDate = obj[18] != null ? LocalDate.parse(obj[18].toString()) : null;
		%>
			<tr>
				<td style="text-align: center;"><%=serialNo++%></td>
				<td style="text-align: center;">M<%=dlrlText(obj,22)%></td>
				<td style="text-align: center;"><%=StringEscapeUtils.escapeHtml4(levelLabel)%></td>
				<td style="<%if(lvl==0){%>font-weight: bold;<%}%>"><%=lvl <= 5 ? dlrlText(obj,9+lvl) : " - "%></td>
				<td style="text-align: center;"><%=dlrlDate(obj,7,sdf1,sdf)%></td>
				<td style="text-align: center;">
					<% if(!endDate.isEqual(orgEndDate)){ %>
						<span style="font-weight: bold;<%if(endDate.isBefore(today)){%>color: maroon;<%}%>"><%=dlrlDate(obj,8,sdf1,sdf)%></span><br>
					<% } %>
					<span style="<%if(endDate.isEqual(orgEndDate)){%>font-weight: bold;<%if(orgEndDate.isBefore(today)){%>color: maroon;<%}}%>"><%=dlrlDate(obj,29,sdf1,sdf)%></span>
				</td>
				<td style="text-align: center;"><%=shownProposed%></td>
				<td><%=dlrlText(obj,24)%></td>
				<td style="text-align: center;"><%=shownProgress%>%</td>
				<td style="text-align: center;">
					<% if(currentProgress==0){ %>
						<span class="assigned">AA</span>
					<% } else if(currentProgress<100 && !orgEndDate.isBefore(today)){ %>
						<span class="ongoing">OG</span>
					<% } else if(currentProgress<100){ %>
						<span class="delay">DO (<%=ChronoUnit.DAYS.between(orgEndDate, today)%>)</span>
					<% } else if(completionDate!=null && !completionDate.isAfter(orgEndDate)){ %>
						<span class="completed">CO</span>
					<% } else if(completionDate!=null){ %>
						<span class="completeddelay">CD (<%=ChronoUnit.DAYS.between(orgEndDate, completionDate)%>)</span>
					<% } else { %>
						<span class="assigned">AA</span>
					<% } %>
				</td>
				<td style="text-align: center;"><%=shownActual%></td>
				<td style="text-align: center;"><%=shownExpectedDate%></td>
				<td><%=shownPlan%></td>
				<td style="text-align: center;"><%=impactText%></td>
				<td style="text-align: center;"><%=delayText%></td>
				<td><%=StringEscapeUtils.escapeHtml4(shownRemarks)%></td>
			</tr>
		<%  }
			if(serialNo == 1){ %>
			<tr><td colspan="16" style="text-align: center;">Nil</td></tr>
		<% } %>
		</tbody>
	</table>
<% } else { %>
					<table style="margin-top: 5px; margin-bottom: 0px;  <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; font-size: 16px; border-collapse: collapse;border: 1px solid black;margin-left:8px" >
							 <thead>
									
								<tr style="font-size:14px; ">
									<th class="std"  style=" border: 1px solid black;width:20px !important;">SN</th>
									<th class="std"  style=" border: 1px solid black;width:20px; ">MS</th>
									<th class="std"  style=" border: 1px solid black;width:20px; ">L</th>
									<th class="std"  style=" border: 1px solid black;width:400px;">Action Plan </th>	
									<th class="std"  style=" border: 1px solid black;width:140px;">Responsibility </th>
									<th class="std"  style=" border: 1px solid black;width:70px;">PDC</th>	
									<th class="std"  style=" border: 1px solid black;width:70px;">Progress </th>
					                 <th class="std"  style=" border: 1px solid black;width:180px;">Remarks</th>
								</tr>
							</thead>
							<tbody style="font-size: 14px;">
								<%if(ActionPlanSixMonths!=null && ActionPlanSixMonths.size()>0){ 
									long milecount=1;
									int countA=1;
									int countB=1;
									int countC=1;
									int countD=1;
									int countE=1;
									String mainMileStone=null;
									String mile=null;
									String mileA=null;
									String mileBid=null;
									if(!ActionPlanSixMonths.isEmpty()){
										mainMileStone=ActionPlanSixMonths.get(0)[0].toString();
										mile=ActionPlanSixMonths.get(0)[2].toString();
										mileA=ActionPlanSixMonths.get(0)[3].toString();
										mileBid=ActionPlanSixMonths.get(0)[1].toString();
									}
									%>
									<%for(Object[] obj:ActionPlanSixMonths){
										
										if(Integer.parseInt(obj[26].toString())<= Integer.parseInt(levelid) ){
										%>
										<%  
										    int lvl = Integer.parseInt(obj[26].toString());
										
										        int[] idCols = {1, 2, 3, 4, 5, 6};
										        Object idObj = obj[idCols[lvl]];
										        long milActId = idObj != null ? Long.parseLong(idObj.toString()) : 0;
										
										        MilestoneActivityFutureProgress fp = milActId > 0 ? futureMap.get(milActId) : null;
										
										        int currentProgress = obj[16] != null ? Integer.parseInt(obj[16].toString()) : 0;
										        int savedProgress   = (fp != null && fp.getProgress() != null) ? fp.getProgress().intValue() : currentProgress;
										        int shownProgressInt = Math.max(savedProgress, currentProgress);   // never below the current %
										        String shownProgress = String.valueOf(shownProgressInt);
										
										        String shownRemarks = (fp != null && fp.getRemarks() != null) ? fp.getRemarks()
										                            : (obj[28] != null ? obj[28].toString() : "");
										
										%>
										<tr>
											<td class="std"  style=" border: 1px solid black;text-align: center"><%=milecount %></td>
											<td class="std"  style="border: 1px solid black; border:1px solid black; text-align: center;<%if(obj[26].toString().equalsIgnoreCase("0")){%> <%}%> ">M<%=obj[22] !=null?StringEscapeUtils.escapeHtml4(obj[22].toString()): " - "%></td>
											
											<td class="std"  style=" border: 1px solid black;text-align: center;border:1px solid black;">
												<%
												if(obj[26].toString().equals("0")) {%>
												<%countA=1;
													countB=1;
													countC=1;
													countD=1;
													countE=1;
												}else if(obj[26].toString().equals("1")) {    
												for (Map.Entry<Integer,String> entry : treeMapLevOne.entrySet()) {
												if(entry.getKey().toString().equalsIgnoreCase(obj[2].toString())){%>
													<%=entry.getValue()!=null?StringEscapeUtils.escapeHtml4(entry.getValue()): " - " %>
												<%}
												}
												    countB=1;
												    countC=1;
													countD=1;
													countE=1;
												}else if(obj[26].toString().equals("2")) { 
													
													for(Map.Entry<Integer, String>entry:treeMapLevTwo.entrySet()){
													if(entry.getKey().toString().equalsIgnoreCase(obj[3].toString())){%>
													<%=entry.getValue()!=null?StringEscapeUtils.escapeHtml4(entry.getValue()): " - " %>
													<%	}
													}
												%>
												<%countC=1;
												countD=1;
												countE=1;
												}else if(obj[26].toString().equals("3")) { %>
												C-<%=countC %>
												<%countC+=1;
												countD=1;
												countE=1;
												}else if(obj[26].toString().equals("4")) { %>
												D-<%=countD %>
												<%
												countD+=1;
												countE=1;
												}else if(obj[26].toString().equals("5")) { %>
													E-<%=countE %>
												<%countE++;
												} %>
											</td>
											<td class="std" style="<%if(obj[26].toString().equals("0")) {%>font-weight:bold;<%}%> text-align:left;border:1px solid black;" >
												<%if(obj[26].toString().equals("0")) {%>
												<p style="text-align: justify"><%=obj[9]!=null?StringEscapeUtils.escapeHtml4(obj[9].toString()): " - " %></p>
												<%}else if(obj[26].toString().equals("1")) { %>
												<p style="text-align: justify"><%=obj[10]!=null?StringEscapeUtils.escapeHtml4(obj[10].toString()): " - "%></p>
												<%}else if(obj[26].toString().equals("2")) { %>
												<p style="text-align: justify"><%=obj[11]!=null?StringEscapeUtils.escapeHtml4(obj[11].toString()): " - "%></p>
												<%}else if(obj[26].toString().equals("3")) { %>
												<p style="text-align: justify"><%=obj[12]!=null?StringEscapeUtils.escapeHtml4(obj[12].toString()): " - "%></p>
												<%}else if(obj[26].toString().equals("4")) { %>
												<p style="text-align: justify"><%=obj[13]!=null?StringEscapeUtils.escapeHtml4(obj[13].toString()): " - "%></p>
												<%}else if(obj[26].toString().equals("5")) { %>
												<p style="text-align: justify"><%=obj[14]!=null?StringEscapeUtils.escapeHtml4(obj[14].toString()): " - "%></p>
												<%}%>
											</td>
											<td class="std"  style=" border: 1px solid black;"><%=obj[24]!=null?StringEscapeUtils.escapeHtml4(obj[24].toString()): " - " %>(<%=obj[25]!=null?StringEscapeUtils.escapeHtml4(obj[25].toString()): " - " %>)</td>
											<td class="std" style="border: 1px solid black; font-size: 12px;font-weight:bold;" >
											<%=obj[8]!=null?sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[8].toString()))):" - " %>
											<%if(!LocalDate.parse(obj[8].toString()).equals(LocalDate.parse(obj[29].toString()))){ %>
											<br><%=obj[29]!=null?sdf.format(sdf1.parse(StringEscapeUtils.escapeHtml4(obj[29].toString()))) :" - "%>
											<%} %>
											</td>
											<td class="std"  style=" border: 1px solid black;text-align: center">
												<%-- <%=obj[16]!=null?StringEscapeUtils.escapeHtml4(obj[16].toString()): " - " %>% --%>
												<%=shownProgress!=null?StringEscapeUtils.escapeHtml4(shownProgress): " - " %>%
											</td>											
								
											<td  class="std"  style="max-width: 80px;border: 1px solid black;">
												<%-- <%if(obj[28]!=null){ %> <%=StringEscapeUtils.escapeHtml4(obj[28].toString()) %> <%} %> --%>
												<%if(shownRemarks!=null){ %> <%=StringEscapeUtils.escapeHtml4(shownRemarks) %> <%} %>
											</td>
										</tr>
									<%milecount++;mile=obj[2].toString();mileA=obj[3].toString();mainMileStone=obj[0].toString();mileBid=obj[1].toString(); }} %>
								<%} else{ %>
								<tr><td class="std"  colspan="9" style="text-align:center; "> Nil</td></tr>
								<%} %>
						</tbody>				
					</table>
<% } /* end of Annexure D */ %>
					  <h1 class="break"></h1>
						
											<div align="center" style="text-decoration: underline">Annexure - E</div>		
					<table style="  <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-top:5px;font-size: 16px;margin-left:8px;margin-bottom:8px; border-collapse: collapse;" >
						<tr>
							<th colspan="8" style="text-align: left; font-weight: 700;"><br>Revised Gantt Chart</th>
						</tr>
					</table>			
					<%if(MilestoneActivityMain != null && !MilestoneActivityMain.isEmpty()){ %>
						<jsp:include page="MomGrantChart.jsp"></jsp:include>
					<%} else {%>
						NIL
					<%} %>					
						
					<%if(actionlist.size()>=0 && !labcode.equalsIgnoreCase("ADE")){ %>
						<h1 class="break"></h1>	
					<div align="center">
				 	<div style="text-align: center ; padding-right: 15px; " ><h3 style="text-decoration: underline;">Annexure - AI</h3></div> 
						<div style="text-align: center;  " class="lastpage" id="lastpage"><h2>ACTION ITEM DETAILS</h2></div>
					
						<table style=" <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-left:10px; font-size: 16px; border-collapse: collapse ;border: 1px solid black ;margin-right: 10px;margin-top:10px;">
						<tbody>
							<tr>
								<th  class="sth" style=" max-width: 40px"> SN </th>
								<th  class="sth" style=" max-width: 210px"> Action Id</th>	
								<th  class="sth" style=" max-width: 600px"> Item</th>				
								<th  class="sth" style=" max-width: 200px"> Responsibility </th>					
								<th  class="sth" style=" width: 100px"> PDC</th>
							</tr>
							
							<% 	
							
							int count =1;
							  	Iterator actIterator = actionlist.entrySet().iterator();
								while(actIterator.hasNext()){	
								Map.Entry mapElement = (Map.Entry)actIterator.next();
					            String key = ((String)mapElement.getKey());
					            ArrayList<Object[]> values=(ArrayList<Object[]>)mapElement.getValue();
								%>
								<tr>
									<td class="std" style="text-align: center;"> <%=count%></td>
									<td  class="std">
										
										<%	int count1=0;
											for(Object obj[]:values){
												 count1++; %>
												<%if(count1==1 ){ %>
													<%if(obj[3]!=null){ %> <%= StringEscapeUtils.escapeHtml4(obj[3].toString())%><%}else{ %> - <%} %>
												<%}else if(count1==values.size() ){ %>
													<%if(obj[3]!=null){ %> <br> - <br> <%= StringEscapeUtils.escapeHtml4(obj[3].toString())%> <%}else{ %> - <%} %>
												<%} %>
										<%} %>
									</td>
									
									<td  class="std" style="padding-left: 5px;padding-right: 5px;text-align: justify;"><%= values.get(0)[1]  %></td>
									<td  class="std" >
									<%	int count2=0;
										for(Object obj[]:values){ %>
										<%if(obj[13]!=null){ %> <%= StringEscapeUtils.escapeHtml4(obj[13].toString())%>,&nbsp;<%=obj[14]!=null?StringEscapeUtils.escapeHtml4(obj[14].toString()): " - " %>
											<%if(count2>=0 && count2<values.size()-1){ %>
											,&nbsp;
											<%} %>
										<%}else{ %> - <%} %>
									<%count2++;} %>
									</td>                       						
									<td  class="std"><%if( values.get(0)[5]!=null){ %> <%=sdf.format(sdf1.parse(values.get(0)[5].toString()))%> <%}else{ %> - <%} %></td>
								</tr>				
							<% count++;} %>
						</tbody>
					</table>
					</div>
					<br>	
					<%}%>
					
					
					
					
					<%} else{%>	
					
				<%if(actionlist.size()>=0){ %>
							
					<div align="center">
				 	<div style="text-align: center ; padding-right: 15px; " ><h3 style="text-decoration: underline;">Annexure - AI</h3></div> 
						<div style="text-align: center;  " class="lastpage" id="lastpage"><h2>ACTION ITEM DETAILS</h2></div>
					
						<table style=" <% if(labcode.equalsIgnoreCase("ADE")){%>width:690px;<%}else{%> width:1020px<%}%> ; margin-left:10px; font-size: 16px; border-collapse: collapse ;border: 1px solid black ;margin-right: 10px;margin-top:10px;">
						<tbody>
							<tr>
								<th  class="sth" style=" max-width: 40px"> SN </th>
								<th  class="sth" style=" max-width: 210px"> Action Id</th>	
								<th  class="sth" style=" max-width: 600px"> Item</th>				
								<th  class="sth" style=" max-width: 200px"> Responsibility </th>					
								<th  class="sth" style=" width: 100px"> PDC</th>
							</tr>
							
							<% 	
							
							int count =1;
							  	Iterator actIterator = actionlist.entrySet().iterator();
								while(actIterator.hasNext()){	
								Map.Entry mapElement = (Map.Entry)actIterator.next();
					            String key = ((String)mapElement.getKey());
					            ArrayList<Object[]> values=(ArrayList<Object[]>)mapElement.getValue();
								%>
								<tr>
									<td class="std" style="text-align: center;"> <%=count%></td>
									<td  class="std">
										
										<%	int count1=0;
											for(Object obj[]:values){
												 count1++; %>
												<%if(count1==1 ){ %>
													<%if(obj[3]!=null){ %> <%= StringEscapeUtils.escapeHtml4(obj[3].toString())%><%}else{ %> - <%} %>
												<%}else if(count1==values.size() ){ %>
													<%if(obj[3]!=null){ %> <br> - <br> <%= StringEscapeUtils.escapeHtml4(obj[3].toString())%> <%}else{ %> - <%} %>
												<%} %>
										<%} %>
									</td>
									
									<td  class="std" style="padding-left: 5px;padding-right: 5px;text-align: justify;"><%= values.get(0)[1]  %></td>
									<td  class="std" >
									<%	int count2=0;
										for(Object obj[]:values){ %>
										<%if(obj[13]!=null){ %> <%= StringEscapeUtils.escapeHtml4(obj[13].toString())%>,&nbsp;<%=obj[14]!=null?StringEscapeUtils.escapeHtml4(obj[14].toString()): " - " %>
											<%if(count2>=0 && count2<values.size()-1){ %>
											,&nbsp;
											<%} %>
										<%}else{ %> - <%} %>
									<%count2++;} %>
									</td>                       						
									<td  class="std"><%if( values.get(0)[5]!=null){ %> <%=sdf.format(sdf1.parse(values.get(0)[5].toString()))%> <%}else{ %> - <%} %></td>
								</tr>				
							<% count++;} %>
						</tbody>
					</table>
					</div>
					<br>	
				<%}} %>

</body>
</html>