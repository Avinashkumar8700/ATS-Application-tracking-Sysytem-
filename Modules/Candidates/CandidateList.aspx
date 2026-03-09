<%@ Page Title="Candidates" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="CandidateList.aspx.cs" Inherits="Modules_Candidates_CandidateList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-user-tie me-2 text-primary"></i>Candidates
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Candidates</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Candidates</li>
                    </ol>
                </nav>
            </div>
            <a href="CandidateForm.aspx" class="btn btn-primary">
                <i class="fas fa-user-plus me-2"></i>Add Candidate
            </a>
        </div>

        <!-- Pipeline Stages -->
        <div class="pipeline-stages mb-3">
            <span class="pipeline-stage active" data-status="All">All</span>
            <span class="pipeline-stage" data-status="Active">Active</span>
            <span class="pipeline-stage" data-status="Selected">Selected</span>
            <span class="pipeline-stage" data-status="Rejected">Rejected</span>
            <span class="pipeline-stage" data-status="Hired">Hired</span>
        </div>

        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblCandidates" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Candidate</th>
                                <th>Contact</th>
                                <th>Job Title</th>
                                <th>Experience</th>
                                <th>Expected Salary</th>
                                <th>Source</th>
                                <th>Stage</th>
                                <th>Status</th>
                                <th>Added</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyCandidates"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- View Candidate Modal -->
        <div class="modal fade" id="viewCandModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Candidate Profile</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body" id="viewCandBody">Loading...</div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var table; var allData = [];

            $(document).ready(function () {
                loadData();
                $('.pipeline-stage').on('click', function () {
                    $('.pipeline-stage').removeClass('active');
                    $(this).addClass('active');
                    var s = $(this).data('status');
                    table.column(8).search(s === 'All' ? '' : ('^' + s + '$'), s !== 'All', false).draw();
                });
            });

            function loadData() {
                $.get('../../Handlers/CandidateHandler.ashx?action=list', function (data) {
                    allData = data.candidates || [];
                    $('#tbodyCandidates').empty();
                    var i = 1;
                    allData.forEach(function (c) {
                        $('#tbodyCandidates').append('<tr>' +
                            '<td>' + i++ + '</td>' +
                            '<td><strong>' + c.FullName + '</strong><br><small class="text-muted">' + c.Email + '</small></td>' +
                            '<td>' + (c.Phone || '–') + '</td>' +
                            '<td>' + c.JobTitle + '</td>' +
                            '<td>' + (c.ExperienceYears || 0) + ' yrs</td>' +
                            '<td>' + (c.ExpectedSalary ? '₹' + parseInt(c.ExpectedSalary).toLocaleString('en-IN') : '–') + '</td>' +
                            '<td>' + (c.SourceName || '–') + '</td>' +
                            '<td><span class="badge bg-info text-dark">' + c.Stage + '</span></td>' +
                            '<td><span class="badge bg-' + statusColor(c.Status) + '">' + c.Status + '</span></td>' +
                            '<td>' + new Date(c.AddedDate).toLocaleDateString('en-IN') + '</td>' +
                            '<td>' +
                            '<button class="btn btn-sm btn-outline-info me-1 btnView" data-id="' + c.CandidateID + '" title="View"><i class="fas fa-eye"></i></button>' +
                            '<a href="CandidateForm.aspx?id=' + c.CandidateID + '" class="btn btn-sm btn-outline-warning me-1" title="Edit"><i class="fas fa-edit"></i></a>' +
                            '<button class="btn btn-sm btn-outline-danger btnDelete" data-id="' + c.CandidateID + '" title="Remove"><i class="fas fa-trash"></i></button>' +
                            '</td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblCandidates')) table.destroy();
                    table = $('#tblCandidates').DataTable({ responsive: true, order: [[9, 'desc']], columnDefs: [{ orderable: false, targets: [10] }] });
                }, 'json');
            }

            $(document).on('click', '.btnView', function () {
                var id = $(this).data('id');
                var c = allData.find(function (x) { return x.CandidateID == id; });
                if (!c) return;
                var html = '<div class="row g-3">' +
                    '<div class="col-md-6"><label class="form-label">Full Name</label><p class="fw-600">' + c.FullName + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Email</label><p>' + c.Email + '</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Phone</label><p>' + (c.Phone || '–') + '</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Experience</label><p>' + (c.ExperienceYears || 0) + ' years</p></div>' +
                    '<div class="col-md-4"><label class="form-label">Current Company</label><p>' + (c.CurrentCompany || '–') + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Expected Salary</label><p>' + (c.ExpectedSalary ? '₹' + parseInt(c.ExpectedSalary).toLocaleString('en-IN') : '–') + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Source</label><p>' + (c.SourceName || '–') + '</p></div>' +
                    '<div class="col-12"><label class="form-label">Skills</label><p>' + (c.Skills || '–') + '</p></div>' +
                    '<div class="col-md-6"><label class="form-label">Stage</label><p><span class="badge bg-info text-dark">' + c.Stage + '</span></p></div>' +
                    '<div class="col-md-6"><label class="form-label">Status</label><p><span class="badge bg-' + statusColor(c.Status) + '">' + c.Status + '</span></p></div>' +
                    '</div>';
                $('#viewCandBody').html(html);
                new bootstrap.Modal('#viewCandModal').show();
            });

            $(document).on('click', '.btnDelete', function () {
                if (!confirm('Remove this candidate?')) return;
                $.get('../../Handlers/CandidateHandler.ashx?action=delete&id=' + $(this).data('id'), function (res) {
                    if (res.success) { showToast('Candidate removed.', 'success'); loadData(); }
                }, 'json');
            });

            function statusColor(s) { return { Active: 'primary', Selected: 'success', Rejected: 'danger', Hired: 'success', Offered: 'info' }[s] || 'secondary'; }
        </script>
    </asp:Content>
