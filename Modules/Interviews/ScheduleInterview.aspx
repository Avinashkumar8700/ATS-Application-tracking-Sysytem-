<%@ Page Title="Schedule Interview" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="ScheduleInterview.aspx.cs" Inherits="Modules_Interviews_ScheduleInterview" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-calendar-plus me-2 text-primary"></i>Schedule Interview
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Schedule Interview</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="InterviewList.aspx">Interviews</a></li>
                        <li class="breadcrumb-item active">Schedule</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-8">
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-calendar-alt text-primary"></i>Interview Details</h6>
                    </div>
                    <div class="card-body">
                        <div class="row g-3">
                            <div class="col-12">
                                <label class="form-label">Candidate <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlCandidate" required>
                                    <option value="">Select Candidate</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Interview Round <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlRound" required>
                                    <option value="">Select Round</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Interviewer <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlInterviewer" required>
                                    <option value="">Select Interviewer</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Date &amp; Time <span class="text-danger">*</span></label>
                                <input type="datetime-local" class="form-control" id="dtInterview" required />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Interview Mode <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlMode">
                                    <option value="In-Person">In-Person</option>
                                    <option value="Online">Online (Video Call)</option>
                                    <option value="Phone">Phone Call</option>
                                </select>
                            </div>
                            <div class="col-12" id="onlineLinkDiv">
                                <label class="form-label">Meeting Link</label>
                                <input type="url" class="form-control" id="txtMeetLink"
                                    placeholder="https://meet.google.com/..." />
                            </div>
                            <div class="col-12" id="venueDiv">
                                <label class="form-label">Venue / Location</label>
                                <input type="text" class="form-control" id="txtVenue"
                                    placeholder="Conference Room A, 3rd Floor" />
                            </div>
                        </div>
                        <div class="mt-4 d-flex gap-2">
                            <button class="btn btn-primary" id="btnSchedule">
                                <i class="fas fa-calendar-check me-2"></i>Schedule Interview
                            </button>
                            <a class="btn btn-outline-secondary" href="InterviewList.aspx">
                                <i class="fas fa-arrow-left me-2"></i>Back
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-4">
                <!-- Interview Rounds Guide -->
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-info-circle text-primary"></i>Round Guide</h6>
                    </div>
                    <div class="card-body">
                        <div class="d-flex flex-column gap-2">
                            <div class="p-2 rounded" style="background:#dbeafe">
                                <div class="fw-700" style="font-size:.82rem;color:#1d4ed8"><i
                                        class="fas fa-user me-2"></i>Round 1: HR Round</div>
                                <div class="text-muted" style="font-size:.75rem">Culture fit, motivation, basic
                                    screening</div>
                            </div>
                            <div class="p-2 rounded" style="background:#ede9fe">
                                <div class="fw-700" style="font-size:.82rem;color:#7c3aed"><i
                                        class="fas fa-laptop-code me-2"></i>Round 2: Skills Test</div>
                                <div class="text-muted" style="font-size:.75rem">Technical assessment / written test
                                </div>
                            </div>
                            <div class="p-2 rounded" style="background:#d1fae5">
                                <div class="fw-700" style="font-size:.82rem;color:#059669"><i
                                        class="fas fa-user-tie me-2"></i>Round 3: Manager Round</div>
                                <div class="text-muted" style="font-size:.75rem">Detailed technical & behavioral</div>
                            </div>
                            <div class="p-2 rounded" style="background:#fef3c7">
                                <div class="fw-700" style="font-size:.82rem;color:#d97706"><i
                                        class="fas fa-handshake me-2"></i>Round 4: HR Negotiation</div>
                                <div class="text-muted" style="font-size:.75rem">Salary negotiation & offer discussion
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            $(document).ready(function () {
                // Load candidates (active ones only)
                $.get('../../Handlers/CandidateHandler.ashx?action=list&status=Active', function (data) {
                    (data.candidates || []).forEach(function (c) {
                        $('#ddlCandidate').append('<option value="' + c.CandidateID + '">' + c.FullName + ' – ' + c.JobTitle + '</option>');
                    });
                }, 'json');

                $.get('../../Handlers/InterviewHandler.ashx?action=roundtypes', function (data) {
                    (data.roundTypes || []).forEach(function (r) {
                        $('#ddlRound').append('<option value="' + r.RoundTypeID + '">' + r.RoundOrder + '. ' + r.RoundName + '</option>');
                    });
                }, 'json');

                $.get('../../Handlers/InterviewHandler.ashx?action=interviewers', function (data) {
                    (data.interviewers || []).forEach(function (u) {
                        $('#ddlInterviewer').append('<option value="' + u.UserID + '">' + u.FullName + '</option>');
                    });
                }, 'json');

                // Mode toggle
                $('#ddlMode').on('change', function () {
                    var m = $(this).val();
                    $('#onlineLinkDiv').toggle(m === 'Online');
                    $('#venueDiv').toggle(m !== 'Online');
                });

                // Set default date to tomorrow
                var d = new Date(); d.setDate(d.getDate() + 1); d.setHours(10, 0, 0);
                $('#dtInterview').val(d.toISOString().substr(0, 16));

                $('#btnSchedule').on('click', function () {
                    var candId = $('#ddlCandidate').val();
                    var roundId = $('#ddlRound').val();
                    var interId = $('#ddlInterviewer').val();
                    var dt = $('#dtInterview').val();
                    if (!candId || !roundId || !interId || !dt) {
                        showToast('Please fill all required fields.', 'warning'); return;
                    }
                    var payload = {
                        InterviewID: 0,
                        CandidateID: parseInt(candId),
                        RoundTypeID: parseInt(roundId),
                        InterviewerID: parseInt(interId),
                        InterviewDate: dt + ':00',
                        InterviewMode: $('#ddlMode').val(),
                        MeetingLink: $('#txtMeetLink').val(),
                        Venue: $('#txtVenue').val()
                    };
                    $.ajax({
                        url: '../../Handlers/InterviewHandler.ashx?action=save',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(payload),
                        beforeSend: function () { $('#btnSchedule').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Scheduling...'); },
                        success: function (res) {
                            $('#btnSchedule').prop('disabled', false).html('<i class="fas fa-calendar-check me-2"></i>Schedule Interview');
                            if (res.success) {
                                showToast('Interview scheduled successfully!', 'success');
                                setTimeout(function () { window.location.href = 'InterviewList.aspx'; }, 1200);
                            } else { showToast(res.message, 'error'); }
                        }
                    });
                });
            });
        </script>
    </asp:Content>
