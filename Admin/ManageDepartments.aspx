<%@ Page Title="Manage Departments" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="ManageDepartments.aspx.cs" Inherits="Admin_ManageDepartments" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-building me-2 text-primary"></i>Manage Departments
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Manage Departments</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Departments</li>
                    </ol>
                </nav>
            </div>
            <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#deptModal" id="btnAddDept">
                <i class="fas fa-plus me-2"></i>Add Department
            </button>
        </div>

        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblDepts" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Department Name</th>
                                <th>Code</th>
                                <th>Head of Dept</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyDepts"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Dept Modal -->
        <div class="modal fade" id="deptModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="deptModalTitle">Add Department</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfDeptID" value="0" />
                        <div class="mb-3"><label class="form-label">Department Name <span
                                    class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="txtDeptName" required />
                        </div>
                        <div class="mb-3"><label class="form-label">Department Code <span
                                    class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="txtDeptCode" maxlength="10" required />
                        </div>
                        <div class="mb-3"><label class="form-label">Head of Department</label>
                            <input type="text" class="form-control" id="txtDeptHead" />
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="btnSaveDept"><i class="fas fa-save me-1"></i>Save</button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var dTable;
            $(document).ready(function () {
                loadDepts();
                $('#btnAddDept').on('click', function () {
                    $('#hfDeptID').val(0); $('#deptModalTitle').text('Add Department');
                    $('#txtDeptName,#txtDeptCode,#txtDeptHead').val('');
                });
                $('#btnSaveDept').on('click', function () {
                    if (!$('#txtDeptName').val() || !$('#txtDeptCode').val()) { showToast('Name and code are required.', 'warning'); return; }
                    $.ajax({
                        url: '../Handlers/AdminHandler.ashx?action=saveDept',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify({ DepartmentID: parseInt($('#hfDeptID').val()), DepartmentName: $('#txtDeptName').val(), DepartmentCode: $('#txtDeptCode').val(), HeadOfDept: $('#txtDeptHead').val() }),
                        success: function (res) {
                            if (res.success) { bootstrap.Modal.getInstance(document.getElementById('deptModal')).hide(); showToast('Department saved!', 'success'); loadDepts(); }
                            else { showToast(res.message, 'error'); }
                        }
                    });
                });
            });

            function loadDepts() {
                $.get('../Handlers/AdminHandler.ashx?action=listDepts', function (data) {
                    var tbody = $('#tbodyDepts').empty();
                    var i = 1;
                    (data.departments || []).forEach(function (d) {
                        tbody.append('<tr><td>' + i++ + '</td><td><strong>' + d.DepartmentName + '</strong></td>' +
                            '<td><code>' + d.DepartmentCode + '</code></td><td>' + (d.HeadOfDept || '–') + '</td>' +
                            '<td><span class="badge bg-success">Active</span></td>' +
                            '<td><button class="btn btn-sm btn-outline-warning me-1 btnEditDept" data-id="' + d.DepartmentID + '" data-name="' + d.DepartmentName + '" data-code="' + d.DepartmentCode + '" data-head="' + (d.HeadOfDept || '') + '"><i class="fas fa-edit"></i></button>' +
                            '<button class="btn btn-sm btn-outline-danger btnDelDept" data-id="' + d.DepartmentID + '"><i class="fas fa-trash"></i></button></td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblDepts')) dTable.destroy();
                    dTable = $('#tblDepts').DataTable({ responsive: true, columnDefs: [{ orderable: false, targets: [5] }] });
                }, 'json');
            }

            $(document).on('click', '.btnEditDept', function () {
                $('#hfDeptID').val($(this).data('id'));
                $('#txtDeptName').val($(this).data('name'));
                $('#txtDeptCode').val($(this).data('code'));
                $('#txtDeptHead').val($(this).data('head'));
                $('#deptModalTitle').text('Edit Department');
                new bootstrap.Modal('#deptModal').show();
            });

            $(document).on('click', '.btnDelDept', function () {
                if (!confirm('Delete this department?')) return;
                $.get('../Handlers/AdminHandler.ashx?action=deleteDept&id=' + $(this).data('id'), function (res) {
                    if (res.success) { showToast('Deleted!', 'success'); loadDepts(); }
                }, 'json');
            });
        </script>
    </asp:Content>
