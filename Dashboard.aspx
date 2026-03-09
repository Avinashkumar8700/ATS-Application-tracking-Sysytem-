<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="Dashboard.aspx.cs" Inherits="Dashboard" %>

    <asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">Dashboard</asp:Content>
    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-th-large me-2 text-primary"></i>Dashboard
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <!-- Welcome Banner -->
        <div class="ats-card mb-3" style="background:linear-gradient(135deg,#2563eb,#7c3aed);border:none;">
            <div class="card-body d-flex align-items-center justify-content-between p-4">
                <div>
                    <h4 class="text-white fw-800 mb-1">Welcome back,
                        <asp:Label ID="lblWelcome" runat="server" />
                    </h4>
                    <p class="text-white-50 mb-0">
                        <i class="fas fa-shield-alt me-1"></i>
                        <asp:Label ID="lblRole" runat="server" />
                        &nbsp;|&nbsp;
                        <i class="far fa-clock me-1"></i>
                        <%= DateTime.Now.ToString("dddd, MMMM dd yyyy") %>
                    </p>
                </div>
                <div class="d-none d-md-block">
                    <i class="fas fa-chart-line text-white-50" style="font-size:4rem;opacity:.3"></i>
                </div>
            </div>
        </div>

        <!-- Stats Row 1 -->
        <div class="row g-3 mb-1">
            <div class="col-xl-3 col-md-6">
                <div class="stat-card blue">
                    <div class="stat-icon"><i class="fas fa-briefcase"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statOpenPos">–</div>
                        <div class="stat-label">Open Positions</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card orange">
                    <div class="stat-icon"><i class="fas fa-clock"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statPending">–</div>
                        <div class="stat-label">Pending Approvals</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card purple">
                    <div class="stat-icon"><i class="fas fa-user-tie"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statCandidates">–</div>
                        <div class="stat-label">Total Candidates</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card green">
                    <div class="stat-icon"><i class="fas fa-user-check"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statHired">–</div>
                        <div class="stat-label">Hired This Month</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Stats Row 2 -->
        <div class="row g-3 mb-3">
            <div class="col-xl-3 col-md-6">
                <div class="stat-card teal">
                    <div class="stat-icon"><i class="fas fa-calendar-check"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statToday">–</div>
                        <div class="stat-label">Interviews Today</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card blue">
                    <div class="stat-icon"><i class="fas fa-calendar-alt"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statScheduled">–</div>
                        <div class="stat-label">Scheduled Interviews</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card orange">
                    <div class="stat-icon"><i class="fas fa-envelope-open"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statOffersPending">–</div>
                        <div class="stat-label">Offers Pending</div>
                    </div>
                </div>
            </div>
            <div class="col-xl-3 col-md-6">
                <div class="stat-card green">
                    <div class="stat-icon"><i class="fas fa-handshake"></i></div>
                    <div class="stat-info">
                        <div class="stat-value" id="statOffersAccepted">–</div>
                        <div class="stat-label">Offers Accepted</div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recruitment Pipeline -->
        <div class="row g-3">
            <div class="col-lg-8">
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-project-diagram text-primary"></i>Recruitment Pipeline
                        </h6>
                        <a href="Modules/Candidates/CandidateList.aspx" class="btn btn-sm btn-outline-primary">View
                            All</a>
                    </div>
                    <div class="card-body p-0">
                        <div class="stage-progress" id="pipelineBar"
                            style="margin:1rem;border-radius:8px;overflow:hidden;">
                            <div class="stage-step done" style="flex:3">Sourced</div>
                            <div class="stage-step done" style="flex:2">Screening</div>
                            <div class="stage-step current" style="flex:4">Interviews</div>
                            <div class="stage-step" style="flex:2">Pre-Offer</div>
                            <div class="stage-step" style="flex:2">Documents</div>
                            <div class="stage-step" style="flex:2">Offered</div>
                            <div class="stage-step" style="flex:1">Hired</div>
                        </div>
                        <div id="recentCandidatesTable" class="px-3 pb-3">
                            <table class="table table-sm" id="tblDashCandidates">
                                <thead>
                                    <tr>
                                        <th>Candidate</th>
                                        <th>Job Title</th>
                                        <th>Stage</th>
                                        <th>Status</th>
                                        <th>Added</th>
                                    </tr>
                                </thead>
                                <tbody id="tbodyDashCandidates">
                                    <tr>
                                        <td colspan="5" class="text-center py-3 text-muted">Loading...</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="ats-card h-100">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-tasks text-primary"></i>Quick Actions</h6>
                    </div>
                    <div class="card-body">
                        <div class="d-grid gap-2">
                            <a href="Modules/JobRequirement/JobRequirementForm.aspx" class="btn btn-primary">
                                <i class="fas fa-plus me-2"></i>New Job Requirement
                            </a>
                            <a href="Modules/Candidates/CandidateForm.aspx" class="btn btn-outline-primary">
                                <i class="fas fa-user-plus me-2"></i>Add Candidate
                            </a>
                            <a href="Modules/Interviews/ScheduleInterview.aspx" class="btn btn-outline-secondary">
                                <i class="fas fa-calendar-plus me-2"></i>Schedule Interview
                            </a>
                            <a href="Modules/OfferLetter/OfferLetterList.aspx" class="btn btn-outline-success">
                                <i class="fas fa-envelope-open-text me-2"></i>View Offer Letters
                            </a>
                        </div>

                        <hr class="my-3" />
                        <h6 class="fw-700 mb-2" style="font-size:.82rem;">Pending Job Approvals</h6>
                        <div id="pendingApprovalsList">
                            <div class="text-muted text-center py-2" style="font-size:.8rem;">Loading...</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            $(document).ready(function () {
                // Load dashboard stats
                $.get('Handlers/DashboardHandler.ashx?action=stats', function (data) {
                    if (data.success) {
                        var s = data.stats;
                        $('#statOpenPos').text(s.OpenPositions);
                        $('#statPending').text(s.PendingApprovals);
                        $('#statCandidates').text(s.TotalCandidates);
                        $('#statHired').text(s.TotalHired);
                        $('#statToday').text(s.InterviewsToday);
                        $('#statScheduled').text(s.ScheduledInterviews);
                        $('#statOffersPending').text(s.OffersPending);
                        $('#statOffersAccepted').text(s.OffersAccepted);
                    }
                }, 'json').fail(function () {
                    // fallback with zeros
                    $('.stat-value').text('0');
                });

                // Load recent candidates
                $.get('Handlers/CandidateHandler.ashx?action=list&limit=5', function (data) {
                    var tbody = $('#tbodyDashCandidates');
                    tbody.empty();
                    if (data.success && data.candidates.length > 0) {
                        data.candidates.forEach(function (c) {
                            var statusBadge = getBadge(c.Status);
                            var stageBadge = '<span class="badge bg-info text-dark">' + c.Stage + '</span>';
                            tbody.append('<tr>' +
                                '<td><strong>' + c.FullName + '</strong><br><small class="text-muted">' + c.Email + '</small></td>' +
                                '<td>' + c.JobTitle + '</td>' +
                                '<td>' + stageBadge + '</td>' +
                                '<td>' + statusBadge + '</td>' +
                                '<td>' + new Date(c.AddedDate).toLocaleDateString('en-IN') + '</td></tr>');
                        });
                    } else {
                        tbody.append('<tr><td colspan="5" class="text-center py-3 text-muted">No candidates yet.</td></tr>');
                    }
                }, 'json');

                // Load pending approvals
                $.get('Handlers/JobRequirementHandler.ashx?action=list&status=Pending', function (data) {
                    var el = $('#pendingApprovalsList');
                    el.empty();
                    if (data.success && data.requirements.length > 0) {
                        data.requirements.slice(0, 4).forEach(function (r) {
                            el.append('<div class="d-flex justify-content-between align-items-center py-1 border-bottom">' +
                                '<div><div style="font-size:.82rem;font-weight:600">' + r.JobTitle + '</div>' +
                                '<div style="font-size:.72rem;color:#64748b">' + r.DepartmentName + ' · ' + r.NumPositions + ' positions</div></div>' +
                                '<a href="Modules/JobRequirement/JobRequirementList.aspx" class="badge bg-warning text-dark" style="text-decoration:none">Pending</a></div>');
                        });
                    } else {
                        el.html('<div class="text-muted text-center py-2" style="font-size:.8rem;"><i class="fas fa-check-circle text-success me-1"></i>All clear!</div>');
                    }
                }, 'json');
            });

            function getBadge(status) {
                var map = { Active: 'primary', Selected: 'success', Rejected: 'danger', Hired: 'success', Offered: 'info' };
                var cls = map[status] || 'secondary';
                return '<span class="badge bg-' + cls + '">' + status + '</span>';
            }
        </script>
    </asp:Content>