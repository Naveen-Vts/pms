<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%
	// include with <jsp:param name="projectId" value="..."/>
	String ehProjectParam = request.getParameter("projectId");
	boolean ehHasProject = ehProjectParam != null && ehProjectParam.trim().matches("\\d+");
	String ehProjectId = ehHasProject ? ehProjectParam.trim() : "0";
%>
<style>
	.eh-box { margin-top: 20px; max-width: 1100px; }
	.eh-scroll { width: 100%; overflow-x: auto; }
	.eh-table { width: 100%; min-width: 750px; border-collapse: collapse; }
	.eh-table th, .eh-table td { border: 1px solid #000; padding: 4px 8px; vertical-align: middle; }
	.eh-table th { text-align: center; }
	.eh-table td.eh-amount { text-align: right; }
	.eh-table td.eh-minor { white-space: pre-line; }
	.eh-msg { text-align: center; }
</style>

<div class="eh-box" id="ehBox_<%=ehProjectId%>">
	<div class="eh-scroll">
		<table class="eh-table">
			<thead>
				<tr>
					<th rowspan="3">Minor Head</th>
					<th rowspan="2">Major Head 4076 &#8211; Capital<br>Sub Major Head &#8211; 05</th>
					<th>Sanctioned</th>
					<th>Expenditure</th>
					<th>Commitment</th>
					<th>In-Pipeline</th>
					<th>Balance</th>
				</tr>
				<tr>
					<th colspan="5">(&#8377; in Cr)</th>
				</tr>
				<tr>
					<th>Heads of Expenditure</th>
					<th>Total (FE)</th>
					<th>Total (FE)</th>
					<th>Total (FE)</th>
					<th>Total (FE)</th>
					<th>Total (FE)</th>
				</tr>
			</thead>
			<tbody>
				<tr><td colspan="7" class="eh-msg"><%= ehHasProject ? "Loading..." : "Project not specified" %></td></tr>
			</tbody>
		</table>
	</div>
</div>

<% if (ehHasProject) { %>
<script>
(function () {
	var projectId = '<%=ehProjectId%>';
	var box  = document.getElementById('ehBox_' + projectId);
	var body = box.querySelector('tbody');
	var FIELDS = ['sanctioned', 'expenditure', 'commitment', 'inPipeline', 'balance'];

	function addCell(tr, text, className) {
		var td = document.createElement('td');
		td.textContent = text;          // textContent keeps data text safe
		if (className) td.className = className;
		tr.appendChild(td);
		return td;
	}

	function message(text) {
		body.textContent = '';
		var tr = document.createElement('tr');
		var td = addCell(tr, text, 'eh-msg');
		td.colSpan = 7;
		body.appendChild(tr);
	}

	function draw(rows, uploaded) {
		if (!rows || rows.length === 0) { message('No data found'); return; }
		body.textContent = '';
		var totals = [0, 0, 0, 0, 0];   // added in paise to avoid decimal errors
		var minorCell = null, lastMinor = null;

		rows.forEach(function (row) {
			var tr = document.createElement('tr');
			if (row.minorHead !== lastMinor) {
				minorCell = addCell(tr, row.minorHead, 'eh-minor');
				lastMinor = row.minorHead;
			} else {
				minorCell.rowSpan += 1;
			}
			addCell(tr, row.headName);
			FIELDS.forEach(function (field, i) {
				var value = row[field];
				if (value !== null && value !== undefined) totals[i] += Math.round(Number(value) * 100);
				addCell(tr, (value === null || value === undefined) ? '' : Number(value).toFixed(2), 'eh-amount');
			});
			body.appendChild(tr);
		});

		var tr = document.createElement('tr');
		var label = addCell(tr, 'TOTAL', 'eh-amount');
		label.colSpan = 2;
		label.style.fontWeight = 'bold';
		totals.forEach(function (t) {
			addCell(tr, uploaded ? (t / 100).toFixed(2) : '', 'eh-amount').style.fontWeight = 'bold';
		});
		body.appendChild(tr);
	}

	fetch('ExpenditureHeadList.htm?projectId=' + projectId)
		.then(function (r) { return r.json(); })
		.then(function (res) {
			if (!res.success) { message(res.message || 'Could not load data'); return; }
			draw(res.rows, res.uploaded);
		})
		.catch(function () { message('Error while loading'); });
})();
</script>
<% } %>