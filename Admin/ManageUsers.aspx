<%@ Page Title="Manage Users" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="ManageUsers.aspx.cs" Inherits="Admin_ManageUsers" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-users me-2 text-primary"></i>Manage Users
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Manage Users</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Users</li>
                    </ol>
                </nav>
            </div>
            <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#userModal" id="btnAddUser">
                <i class="fas fa-user-plus me-2"></i>Add User
            </button>
        </div>

        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblUsers" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Name</th>
                                <th>Username</th>
                                <th>Email</th>
                                <th>Role</th>
                                <th>Department</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyUsers"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- User Modal -->
        <div class="modal fade" id="userModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="userModalTitle">Add New User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfUserID" value="0" />
                        <div class="row g-3">
                            <div class="col-12"><label class="form-label">Full Name <span
                                        class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="txtUserName" required />
                            </div>
                            <div class="col-md-6"><label class="form-label">Username <span
                                        class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="txtUsername" required />
                            </div>
                            <div class="col-md-6"><label class="form-label">Email <span
                                        class="text-danger">*</span></label>
                                <input type="email" class="form-control" id="txtUserEmail" required />
                            </div>
                            <div class="col-md-6"><label class="form-label">Password <span id="pwdRequired"
                                        class="text-danger">*</span></label>
                                <input type="password" class="form-control" id="txtUserPwd"
                                    placeholder="Leave blank to keep current" />
                            </div>
                            <div class="col-md-6"><label class="form-label">Phone</label>
                                <input type="text" class="form-control" id="txtUserPhone" />
                            </div>
                            <div class="col-md-6"><label class="form-label">Role <span
                                        class="text-danger">*</span></label>
                                <select class="form-select" id="ddlUserRole" required>
                                    <option value="">Select Role</option>
                                    <option value="1">Admin</option>
                                    <option value="2">HR Manager</option>
                                    <option value="3">HR Recruiter</option>
                                    <option value="4">Interviewer</option>
                                    <option value="5">Department Head</option>
                                </select>
                            </div>
                            <div class="col-md-6"><label class="form-label">Department</label>
                                <select class="form-select" id="ddlUserDept">
                                    <option value="">Select Department</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="btnSaveUser"><i class="fas fa-save me-1"></i>Save
                            User</button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var usTable;
            $(document).ready(function () {
                loadUsers();
                loadDepts();

                $('#btnAddUser').on('click', function () {
                    $('#hfUserID').val(0); $('#userModalTitle').text('Add New User');
                    $('#txtUserName,#txtUsername,#txtUserEmail,#txtUserPwd,#txtUserPhone').val('');
                    $('#ddlUserRole, #ddlUserDept').val('');
                });

                $('#btnSaveUser').on('click', function () {
                    if (!$('#txtUserName').val() || !$('#txtUsername').val() || !$('#ddlUserRole').val()) {
                        showToast('Please fill required fields.', 'warning'); return;
                    }
                    var isNew = $('#hfUserID').val() == '0';
                    if (isNew && !$('#txtUserPwd').val()) { showToast('Password is required for new user.', 'warning'); return; }

                    $.ajax({
                        url: '../Handlers/AdminHandler.ashx?action=saveUser',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify({
                            UserID: parseInt($('#hfUserID').val()), FullName: $('#txtUserName').val(),
                            Username: $('#txtUsername').val(), Email: $('#txtUserEmail').val(),
                            Password: $('#txtUserPwd').val(), RoleID: parseInt($('#ddlUserRole').val()),
                            DepartmentID: $('#ddlUserDept').val() ? parseInt($('#ddlUserDept').val()) : null,
                            Phone: $('#txtUserPhone').val()
                        }),
                        success: function (res) {
                            if (res.success) {
                                bootstrap.Modal.getInstance(document.getElementById('userModal')).hide();
                                showToast('User saved!', 'success'); loadUsers();
                            } else { showToast(res.message, 'error'); }
                        }
                    });
                });
            });

            function loadUsers() {
                $.get('../Handlers/AdminHandler.ashx?action=listUsers', function (data) {
                    var tbody = $('#tbodyUsers').empty();
                    var i = 1;
                    (data.users || []).forEach(function (u) {
                        var status = u.IsActive ? '<span class="badge bg-success">Active</span>' : '<span class="badge bg-secondary">Inactive</span>';
                        tbody.append('<tr><td>' + i++ + '</td><td><strong>' + u.FullName + '</strong></td>' +
                            '<td><code>' + u.Username + '</code></td><td>' + u.Email + '</td>' +
                            '<td><span class="badge bg-primary">' + u.RoleName + '</span></td>' +
                            '<td>' + (u.DepartmentName || '–') + '</td><td>' + status + '</td>' +
                            '<td><button class="btn btn-sm btn-outline-warning btnEditUser" data-id="' + u.UserID + '"><i class="fas fa-edit"></i></button> ' +
                            '<button class="btn btn-sm btn-outline-danger btnToggleUser" data-id="' + u.UserID + '" data-active="' + u.IsActive + '"><i class="fas fa-power-off"></i></button></td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblUsers')) usTable.destroy();
                    usTable = $('#tblUsers').DataTable({ responsive: true, columnDefs: [{ orderable: false, targets: [7] }] });
                }, 'json');
            }

            function loadDepts() {
                $.get('../Handlers/JobRequirementHandler.ashx?action=departments', function (data) {
                    (data.departments || []).forEach(function (d) {
                        $('#ddlUserDept').append('<option value="' + d.DepartmentID + '">' + d.DepartmentName + '</option>');
                    });
                }, 'json');
            }

            $(document).on('click', '.btnToggleUser', function () {
                var id = $(this).data('id'); var active = $(this).data('active');
                if (!confirm('Toggle user status?')) return;
                $.get('../Handlers/AdminHandler.ashx?action=toggleUser&id=' + id, function (res) {
                    if (res.success) { showToast('User status updated!', 'success'); loadUsers(); }
                }, 'json');
            });
        </script>
    </asp:Content>
