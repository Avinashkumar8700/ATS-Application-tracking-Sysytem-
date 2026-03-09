<%@ Page Title="Job Requirements" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="JobRequirementList.aspx.cs" Inherits="Modules_JobRequirement_JobRequirementList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-briefcase me-2 text-primary"></i>Job Requirements
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Job Requirements</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Job Requirements</li>
                    </ol>
                </nav>
            </div>
            <a href="<%=ResolveUrl("~/Modules/JobRequirement/JobRequirementForm.aspx")%>" class="btn btn-primary">
                <i class="fas fa-plus me-2"></i>New Requirement
            </a>
        </div>

        <!-- Status Filter Buttons -->
        <div class="pipeline-stages mb-3">
            <span class="pipeline-stage active" data-status="All">All <span class="stage-count"
                    id="cntAll">0</span></span>
            <span class="pipeline-stage" data-status="Pending">Pending <span class="stage-count"
                    id="cntPending">0</span></span>
            <span class="pipeline-stage" data-status="Approved">Approved <span class="stage-count"
                    id="cntApproved">0</span></span>
            <span class="pipeline-stage" data-status="Rejected">Rejected <span class="stage-count"
                    id="cntRejected">0</span></span>
        </div>

        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblJobReqs" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Job Title</th>
                                <th>Department</th>
                                <th>Positions</th>
                                <th>Exp (yrs)</th>
                                <th>Salary Range</th>
                                <th>Requested By</th>
                                <th>Date</th>
                                <th>Candidates</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyJobReqs"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Approve/Reject Modal -->
        <div class="modal fade" id="approvalModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="approvalModalTitle">Approve Job Requirement</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfApprovalJobReqID" />
                        <input type="hidden" id="hfApprovalAction" />
                        <div class="mb-3">
                            <label class="form-label">Job Title</label>
                            <input type="text" class="form-control" id="approvalJobTitle" readonly />
                        </div>
                        <div>
                            <label class="form-label">Remarks <small class="text-muted">(optional)</small></label>
                            <textarea class="form-control" id="approvalRemarks" rows="3"
                                placeholder="Enter your remarks..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-success" id="btnApprove"><i
                                class="fas fa-check me-1"></i>Approve</button>
                        <button class="btn btn-danger" id="btnReject"><i class="fas fa-times me-1"></i>Reject</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- View Details Modal -->
        <div class="modal fade" id="detailsModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Job Requirement Details</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body" id="detailsModalBody">Loading...</div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var table;
            var allData = [];
            var isHRManager = <%=ATS.App_Code.SessionHelper.IsHRManager.ToString().ToLower() %>;
            var isAdmin = <%=ATS.App_Code.SessionHelper.IsAdmin.ToString().ToLower() %>;

            $(document).ready(function () {
                loadData();

                // Status filter
                $('.pipeline-stage').on('click', function () {
                    $('.pipeline-stage').removeClass('active');
                    $(this).addClass('active');
                    var status = $(this).data('status');
                    if (status === 'All') {
                        table.column(9).search('').draw();
                    } else {
                        table.column(9).search('^' + status + '$', true, false).draw();
                    }
                });
            });

            function loadData() {
                $.get('../../Handlers/JobRequirementHandler.ashx?action=list', function (data) {
                    $('#tbodyJobReqs').empty();
                    allData = data.requirements || [];

                    // Update counts
                    var counts = { All: allData.length, Pending: 0, Approved: 0, Rejected: 0 };
                    allData.forEach(function (r) { if (counts[r.Status] !== undefined) counts[r.Status]++; });
                    $('#cntAll').text(counts.All);
                    $('#cntPending').text(counts.Pending);
                    $('#cntApproved').text(counts.Approved);
                    $('#cntRejected').text(counts.Rejected);

                    var i = 1;
                    allData.forEach(function (r) {
                        var salaryRange = r.SalaryRangeMin && r.SalaryRangeMax
                            ? '₹' + formatNum(r.SalaryRangeMin) + ' – ₹' + formatNum(r.SalaryRangeMax)
                            : '–';
                        var statusBadge = getStatusBadge(r.Status);
                        var canApprove = (isHRManager || isAdmin) && r.Status === 'Pending';
                        var approveBtns = canApprove
                            ? '<button class="btn btn-xs btn-success btn-sm me-1 btnApproveReject" data-id="' + r.JobReqID + '" data-title="' + r.JobTitle + '" data-action="Approved"><i class="fas fa-check"></i></button>' +
                            '<button class="btn btn-xs btn-danger btn-sm me-1 btnApproveReject" data-id="' + r.JobReqID + '" data-title="' + r.JobTitle + '" data-action="Rejected"><i class="fas fa-times"></i></button>'
                            : '';

                        $('#tbodyJobReqs').append('<tr>' +
                            '<td>' + i++ + '</td>' +
                            '<td><strong>' + r.JobTitle + '</strong></td>' +
                            '<td>' + r.DepartmentName + '</td>' +
                            '<td class="text-center">' + r.NumPositions + '</td>' +
                            '<td class="text-center">' + r.MinExperience + '+</td>' +
                            '<td>' + salaryRange + '</td>' +
                            '<td>' + r.RequestedBy + '</td>' +
                            '<td>' + formatDate(r.RequestDate) + '</td>' +
                            '<td class="text-center"><span class="badge bg-primary">' + (r.CandidateCount || 0) + '</span></td>' +
                            '<td>' + statusBadge + '</td>' +
                            '<td>' +
                            '<button class="btn btn-sm btn-outline-info me-1 btnView" data-id="' + r.JobReqID + '" title="View"><i class="fas fa-eye"></i></button>' +
                            '<a href="JobRequirementForm.aspx?id=' + r.JobReqID + '" class="btn btn-sm btn-outline-warning me-1" title="Edit"><i class="fas fa-edit"></i></a>' +
                            approveBtns +
                            '</td></tr>');
                    });

                    if ($.fn.DataTable.isDataTable('#tblJobReqs')) { table.destroy(); }
                    table = $('#tblJobReqs').DataTable({ responsive: true, order: [[7, 'desc']], columnDefs: [{ orderable: false, targets: [10] }] });

                }, 'json');
            }

            // Approve/Reject button click
            $(document).on('click', '.btnApproveReject', function () {
                $('#hfApprovalJobReqID').val($(this).data('id'));
                $('#hfApprovalAction').val($(this).data('action'));
                $('#approvalJobTitle').val($(this).data('title'));
                $('#approvalRemarks').val('');
                var action = $(this).data('action');
                $('#approvalModalTitle').text(action === 'Approved' ? 'Approve Job Requirement' : 'Reject Job Requirement');
                new bootstrap.Modal('#approvalModal').show();
            });

            // Approve / Reject submit
            $('#btnApprove').on('click', function () { submitApproval('Approved'); });
            $('#btnReject').on('click', function () { submitApproval('Rejected'); });

            function submitApproval(action) {
                var data = { JobReqID: $('#hfApprovalJobReqID').val(), Status: action, Remarks: $('#approvalRemarks').val() };
                $.ajax({
                    url: '../../Handlers/JobRequirementHandler.ashx?action=approve',
                    type: 'POST',
                    contentType: 'application/json',
                    dataType: 'json',
                    data: JSON.stringify(data),
                    success: function (res) {
                        if (res.success) {
                            bootstrap.Modal.getInstance(document.getElementById('approvalModal')).hide();
                            showToast('Requirement ' + action.toLowerCase() + ' successfully.', 'success');
                            loadData();
                        } else {
                            showToast(res.message, 'error');
                        }
                    }
                });
            }

            // View details
            $(document).on('click', '.btnView', function () {
                var id = $(this).data('id');
                var r = allData.find(function (x) { return x.JobReqID == id; });
                if (!r) return;
                var html = '<div class="row g-3">' +
                    '<div class="col-md-6"><label class="form-label">Job Title</label><p class="fw-600">' + r.JobTitle + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Department</label><p>' + r.DepartmentName + '</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Positions</label><p>' + r.NumPositions + '</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Min Experience</label><p>' + r.MinExperience + ' years</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Status</label><p>' + getStatusBadge(r.Status) + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Salary Range</label><p>' + (r.SalaryRangeMin ? '₹' + formatNum(r.SalaryRangeMin) + ' – ₹' + formatNum(r.SalaryRangeMax) : 'Not specified') + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Requested By</label><p>' + r.RequestedBy + '</p></div>' +
                    '<div class="col-12"><label class="form-label">Job Description</label><p style="white-space:pre-wrap">' + (r.JobDescription || 'N/A') + '</p></div>' +
                    (r.ApprovedBy ? '<div class="col-md-6"><label class="form-label">Approved By</label><p>' + r.ApprovedBy + '</p></div>' : '') +
                    (r.ApprovalRemarks ? '<div class="col-12"><label class="form-label">Remarks</label><p>' + r.ApprovalRemarks + '</p></div>' : '') +
                    '</div>';
                $('#detailsModalBody').html(html);
                new bootstrap.Modal('#detailsModal').show();
            });

            function getStatusBadge(s) {
                var map = { Pending: 'warning', Approved: 'success', Rejected: 'danger' };
                return '<span class="badge bg-' + (map[s] || 'secondary') + '">' + s + '</span>';
            }
            function formatNum(n) { return parseInt(n).toLocaleString('en-IN'); }
            function formatDate(d) { return d ? new Date(d).toLocaleDateString('en-IN') : '–'; }
        </script>
    </asp:Content>
