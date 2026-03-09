<%@ Page Title="Requirement Allocation" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="AllocationList.aspx.cs" Inherits="Modules_Allocation_AllocationList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-tasks me-2 text-primary"></i>Requirement Allocation
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Requirement Allocation</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Allocation</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="ats-card">
            <div class="card-header">
                <h6 class="card-title"><i class="fas fa-clipboard-list text-primary"></i>Approved Job Requirements</h6>
                <small class="text-muted">Assign HR Recruiters to approved requirements</small>
            </div>
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblAllocations" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Job Title</th>
                                <th>Department</th>
                                <th>Positions</th>
                                <th>Candidates</th>
                                <th>Assigned Recruiter</th>
                                <th>Priority</th>
                                <th>Due Date</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyAllocations"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Allocate Modal -->
        <div class="modal fade" id="allocateModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-user-plus me-2"></i>Allocate Recruiter</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfAllocationID" value="0" />
                        <input type="hidden" id="hfAllocJobReqID" />
                        <div class="mb-3">
                            <label class="form-label">Job Title</label>
                            <input type="text" class="form-control" id="allocJobTitle" readonly />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Assign HR Recruiter <span class="text-danger">*</span></label>
                            <select class="form-select" id="ddlRecruiter" required>
                                <option value="">Select Recruiter</option>
                            </select>
                        </div>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Number of Positions <span class="text-danger">*</span></label>
                                <input type="number" class="form-control" id="allocPositions" min="1" value="1"
                                    required />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Priority <span class="text-danger">*</span></label>
                                <select class="form-select" id="allocPriority" required>
                                    <option value="Low">Low</option>
                                    <option value="Medium" selected>Medium</option>
                                    <option value="High">High</option>
                                    <option value="Critical">Critical</option>
                                </select>
                            </div>
                            <div class="col-12">
                                <label class="form-label">Due Date <span class="text-danger">*</span></label>
                                <input type="date" class="form-control" id="allocDueDate" required />
                            </div>
                            <div class="col-12">
                                <label class="form-label">Notes</label>
                                <textarea class="form-control" id="allocNotes" rows="2"
                                    placeholder="Additional instructions..."></textarea>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="btnSaveAlloc"><i class="fas fa-save me-1"></i>Save
                            Allocation</button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var table;
            $(document).ready(function () {
                loadData();
                loadRecruiters();

                $('#btnSaveAlloc').on('click', function () {
                    var data = {
                        AllocationID: parseInt($('#hfAllocationID').val()),
                        JobReqID: parseInt($('#hfAllocJobReqID').val()),
                        RecruiterID: parseInt($('#ddlRecruiter').val()),
                        NumPositions: parseInt($('#allocPositions').val()),
                        Priority: $('#allocPriority').val(),
                        DueDate: $('#allocDueDate').val(),
                        Notes: $('#allocNotes').val()
                    };
                    if (!data.RecruiterID || !data.DueDate) { showToast('Please fill all required fields.', 'warning'); return; }

                    $.ajax({
                        url: '../../Handlers/AllocationHandler.ashx?action=save',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(data),
                        success: function (res) {
                            if (res.success) {
                                bootstrap.Modal.getInstance(document.getElementById('allocateModal')).hide();
                                showToast('Allocation saved successfully!', 'success');
                                loadData();
                            } else { showToast(res.message, 'error'); }
                        }
                    });
                });
            });

            function loadData() {
                $.get('../../Handlers/AllocationHandler.ashx?action=list', function (data) {
                    var tbody = $('#tbodyAllocations').empty();
                    var i = 1;
                    data.requirements.forEach(function (r) {
                        var priority = r.Priority ? '<span class="badge bg-' + getPriorityColor(r.Priority) + '">' + r.Priority + '</span>' : '–';
                        var status = r.RecruiterName
                            ? '<span class="badge bg-success">Allocated</span>'
                            : '<span class="badge bg-warning">Unallocated</span>';
                        tbody.append('<tr>' +
                            '<td>' + i++ + '</td>' +
                            '<td><strong>' + r.JobTitle + '</strong></td>' +
                            '<td>' + r.DepartmentName + '</td>' +
                            '<td class="text-center">' + r.NumPositions + '</td>' +
                            '<td class="text-center"><span class="badge bg-primary">' + (r.CandidateCount || 0) + '</span></td>' +
                            '<td>' + (r.RecruiterName || '<span class="text-muted">Not assigned</span>') + '</td>' +
                            '<td>' + priority + '</td>' +
                            '<td>' + (r.DueDate ? formatDate(r.DueDate) : '–') + '</td>' +
                            '<td>' + status + '</td>' +
                            '<td><button class="btn btn-sm btn-primary btnAllocate" data-id="' + r.JobReqID + '" data-allocid="' + (r.AllocationID || 0) + '" data-title="' + r.JobTitle + '" data-pos="' + r.NumPositions + '">' +
                            '<i class="fas fa-user-plus me-1"></i>' + (r.AllocationID ? 'Re-allocate' : 'Allocate') + '</button></td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblAllocations')) table.destroy();
                    table = $('#tblAllocations').DataTable({ responsive: true });
                }, 'json');
            }

            function loadRecruiters() {
                $.get('../../Handlers/AllocationHandler.ashx?action=recruiters', function (data) {
                    data.recruiters.forEach(function (r) {
                        $('#ddlRecruiter').append('<option value="' + r.UserID + '">' + r.FullName + '</option>');
                    });
                }, 'json');
            }

            $(document).on('click', '.btnAllocate', function () {
                $('#hfAllocJobReqID').val($(this).data('id'));
                $('#hfAllocationID').val($(this).data('allocid'));
                $('#allocJobTitle').val($(this).data('title'));
                $('#allocPositions').val($(this).data('pos'));
                var tomorrow = new Date(); tomorrow.setDate(tomorrow.getDate() + 14);
                $('#allocDueDate').val(tomorrow.toISOString().substr(0, 10));
                new bootstrap.Modal('#allocateModal').show();
            });

            function getPriorityColor(p) { return { Low: 'secondary', Medium: 'warning', High: 'danger', Critical: 'dark' }[p] || 'secondary'; }
            function formatDate(d) { return d ? new Date(d).toLocaleDateString('en-IN') : '–'; }
        </script>
    </asp:Content>
