<%@ page language="java" contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1"%>
<%
	// include with <jsp:param name="projectId" value="..."/>
	long ehProjectId = Long.parseLong(request.getParameter("projectId"));
%>
<style>
	.eh-box { margin-top: 20px; max-width: 1100px; }
	.eh-tools { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: flex-end; margin-bottom: 8px; }
	.eh-scroll { width: 100%; overflow-x: auto; }
	.eh-table { width: 100%; min-width: 750px; border-collapse: collapse; }
	.eh-table th, .eh-table td { border: 1px solid #000; padding: 4px 8px; vertical-align: middle; }
	.eh-table th { text-align: center; }
	.eh-table td.eh-amount { text-align: right; }
	.eh-table td.eh-minor { white-space: pre-line; }
	.eh-errors { display: none; text-align: left; max-height: 200px; overflow-y: auto; }
</style>

<div class="eh-box" id="ehBox_<%=ehProjectId%>">
	<div class="eh-tools">
		<a class="btn btn-sm btn-info" href="ExpenditureHeadTemplate.htm"><i class="fa fa-download"></i> Download Template</a>
		<input type="file" class="eh-file" accept=".xlsx">
		<button type="button" class="btn btn-sm btn-success eh-upload"><i class="fa fa-file-excel-o"></i> Upload Excel</button>
	</div>
	<div class="alert alert-danger eh-errors" role="alert"></div>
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
			<tbody></tbody>
		</table>
	</div>
</div>

<script>
(function () {
	var projectId = '<%=ehProjectId%>';
	var box    = document.getElementById('ehBox_' + projectId);
	var body   = box.querySelector('tbody');
	var input  = box.querySelector('.eh-file');
	var button = box.querySelector('.eh-upload');
	var errors = box.querySelector('.eh-errors');
	var FIELDS = ['sanctioned', 'expenditure', 'commitment', 'inPipeline', 'balance'];
	var uploaded = false;

	function addCell(tr, text, className) {
		var td = document.createElement('td');
		td.textContent = text;          // textContent keeps file text safe
		if (className) td.className = className;
		tr.appendChild(td);
		return td;
	}

	function draw(rows) {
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
				if (value !== null) totals[i] += Math.round(Number(value) * 100);
				addCell(tr, value === null ? '' : Number(value).toFixed(2), 'eh-amount');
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

	function showErrors(message, list) {
		errors.textContent = '';
		var title = document.createElement('b');
		title.textContent = message;
		errors.appendChild(title);
		var ul = document.createElement('ul');
		(list || []).forEach(function (text) {
			var li = document.createElement('li');
			li.textContent = text;
			ul.appendChild(li);
		});
		errors.appendChild(ul);
		errors.style.display = 'block';
	}

	function load() {
		fetch('ExpenditureHeadList.htm?projectId=' + projectId)
			.then(function (r) { return r.json(); })
			.then(function (res) {
				if (!res.success) { showErrors(res.message); return; }
				uploaded = res.uploaded;
				draw(res.rows);
			})
			.catch(function () { showErrors('Error while loading'); });
	}

	button.addEventListener('click', function () {
		errors.style.display = 'none';
		var file = input.files[0];
		if (!file) { showErrors('Please choose an Excel file'); return; }
		if (!/\.xlsx$/i.test(file.name)) { showErrors('Only .xlsx files are accepted'); return; }
		if (uploaded && !confirm('This will replace the data uploaded earlier. Continue?')) return;

		var data = new FormData();
		data.append('projectId', projectId);
		data.append('file', file);
		var headers = {};
		headers['${_csrf.headerName}'] = '${_csrf.token}';

		button.disabled = true;
		fetch('ExpenditureHeadUpload.htm', { method: 'POST', headers: headers, body: data })
			.then(function (r) { return r.json(); })
			.then(function (res) {
				if (res.success) {
					input.value = '';
					alert(res.message);
					load();
				} else {
					showErrors(res.message || 'Upload failed', res.errors);
				}
			})
			.catch(function () { showErrors('Error while uploading'); })
			.finally(function () { button.disabled = false; });
	});

	load();
})();
</script>
