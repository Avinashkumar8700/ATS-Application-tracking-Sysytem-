<%@ Page Title="Interview Scheduling" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="InterviewList.aspx.cs" Inherits="Modules_Interviews_InterviewList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-calendar-check me-2 text-primary"></i>Interview Scheduling
    </asp:Content>

    <asp:Content ID="HeadContent" ContentPlaceHolderID="HeadContent" runat="server">
        <style>
            /* ── Round Tabs ── */
            .round-tabs-wrapper {
                display: flex;
                gap: 6px;
                flex-wrap: wrap;
                margin-bottom: 20px;
            }

            .round-tab {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                padding: 8px 18px;
                border-radius: 50px;
                font-size: .82rem;
                font-weight: 600;
                cursor: pointer;
                border: 2px solid transparent;
                transition: all .2s ease;
                background: #f1f5f9;
                color: #64748b;
                user-select: none;
            }

            .round-tab:hover {
                background: #e2e8f0;
                color: #334155;
            }

            .round-tab.active {
                background: var(--primary-color, #4361ee);
                color: #fff;
                border-color: var(--primary-color, #4361ee);
                box-shadow: 0 4px 12px rgba(67, 97, 238, .30);
            }

            .round-tab .tab-count {
                background: rgba(255, 255, 255, .25);
                color: inherit;
                font-size: .72rem;
                padding: 1px 7px;
                border-radius: 50px;
                min-width: 22px;
                text-align: center;
            }

            .round-tab:not(.active) .tab-count {
                background: #cbd5e1;
                color: #475569;
            }

            /* ── Round indicator icon colours ── */
            .round-icon {
                font-size: .8rem;
            }

            .round-tab[data-round="all"] .round-icon {
                color: #6366f1;
            }

            .round-tab[data-round="1"] .round-icon {
                color: #3b82f6;
            }

            .round-tab[data-round="2"] .round-icon {
                color: #8b5cf6;
            }

            .round-tab[data-round="3"] .round-icon {
                color: #10b981;
            }

            .round-tab[data-round="4"] .round-icon {
                color: #f59e0b;
            }

            .round-tab.active .round-icon {
                color: rgba(255, 255, 255, .85);
            }

            /* ── Candidate cell ── */
            .cand-cell .cand-name {
                font-weight: 600;
                font-size: .88rem;
            }

            .cand-cell .cand-job {
                font-size: .75rem;
                color: #94a3b8;
            }

            /* ── Progress stepper inside table ── */
            .round-stepper {
                display: inline-flex;
                gap: 3px;
                align-items: center;
            }

            .step-dot {
                width: 8px;
                height: 8px;
                border-radius: 50%;
                background: #e2e8f0;
            }

            .step-dot.done {
                background: #10b981;
            }

            .step-dot.active {
                background: #4361ee;
            }

            /* ── Action buttons ── */
            .btn-result {
                font-size: .76rem;
                padding: 4px 10px;
            }

            .btn-schedule-next {
                font-size: .76rem;
                padding: 4px 10px;
                background: linear-gradient(135deg, #10b981, #059669);
                border: none;
                color: #fff;
                border-radius: 6px;
                transition: opacity .2s;
            }

            .btn-schedule-next:hover {
                opacity: .88;
                color: #fff;
            }

            /* ── Schedule modal helper ── */
            #scheduleNextModal .modal-header {
                background: linear-gradient(135deg, #4361ee, #3a0ca3);
                color: #fff;
            }

            #scheduleNextModal .btn-close {
                filter: invert(1);
            }

            #scheduleNextModal .form-label {
                font-size: .82rem;
                font-weight: 600;
                color: #475569;
            }

            .context-banner {
                background: #eff6ff;
                border-left: 4px solid #4361ee;
                padding: 10px 14px;
                border-radius: 0 8px 8px 0;
                font-size: .82rem;
                color: #1e40af;
            }

            .context-banner strong {
                display: block;
                font-size: .88rem;
            }

            /* Empty state */
            .empty-tab {
                text-align: center;
                padding: 48px 20px;
                color: #94a3b8;
            }

            .empty-tab i {
                font-size: 2.5rem;
                margin-bottom: 12px;
                display: block;
            }
        </style>
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Interview Scheduling</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl(" ~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Interviews</li>
                    </ol>
                </nav>
            </div>
            <a href="ScheduleInterview.aspx" class="btn btn-outline-primary btn-sm">
                <i class="fas fa-calendar-plus me-2"></i>Schedule from Scratch
            </a>
        </div>

        <!-- ── Round Tabs (built dynamically by JS) ── -->
        <div class="round-tabs-wrapper" id="roundTabsWrapper">
            <div class="round-tab active" data-round="all" id="tabAll">
                <i class="fas fa-layer-group round-icon"></i>All Rounds
                <span class="tab-count" id="cntAll">0</span>
            </div>
            <!-- Extra tabs injected by JS -->
        </div>

        <!-- ── Table Card ── -->
        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblInterviews" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Candidate</th>
                                <th>Round</th>
                                <th>Interviewer</th>
                                <th>Date &amp; Time</th>
                                <th>Mode</th>
                                <th>Status</th>
                                <th>Result</th>
                                <th style="min-width:160px">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyInterviews"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ══════════════════════════════════════════════
             Modal 1 – Update Result  (existing, unchanged)
             ══════════════════════════════════════════════ -->
        <div class="modal fade" id="resultModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-clipboard-check me-2"></i>Update Interview Result</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfInterviewID" />
                        <div class="mb-3">
                            <label class="form-label">Candidate</label>
                            <input type="text" class="form-control" id="resultCandidateName" readonly />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Round</label>
                            <input type="text" class="form-control" id="resultRound" readonly />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Result <span class="text-danger">*</span></label>
                            <div class="d-flex gap-2 mt-1">
                                <button type="button" class="btn btn-outline-success resultBtn" data-val="Pass">
                                    <i class="fas fa-check me-1"></i>Pass
                                </button>
                                <button type="button" class="btn btn-outline-danger resultBtn" data-val="Fail">
                                    <i class="fas fa-times me-1"></i>Fail
                                </button>
                                <button type="button" class="btn btn-outline-warning resultBtn" data-val="Hold">
                                    <i class="fas fa-pause me-1"></i>Hold
                                </button>
                            </div>
                            <input type="hidden" id="hfResult" />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Rating (1-5)</label>
                            <select class="form-select" id="ddlRating">
                                <option value="">Select</option>
                                <option value="5">⭐⭐⭐⭐⭐ Excellent</option>
                                <option value="4">⭐⭐⭐⭐ Good</option>
                                <option value="3">⭐⭐⭐ Average</option>
                                <option value="2">⭐⭐ Below Average</option>
                                <option value="1">⭐ Poor</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label">Feedback</label>
                            <textarea class="form-control" id="txtFeedback" rows="3"
                                placeholder="Provide your detailed feedback..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="btnSaveResult">Save Result</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- ══════════════════════════════════════════════
             Modal 2 – Schedule Next Round  (NEW)
             ══════════════════════════════════════════════ -->
        <div class="modal fade" id="scheduleNextModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="fas fa-calendar-plus me-2"></i>Schedule Next Interview Round
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <!-- Hidden state -->
                        <input type="hidden" id="snCandidateID" />
                        <input type="hidden" id="snCurrentRoundOrder" />

                        <!-- Context banner -->
                        <div class="context-banner mb-4" id="snContextBanner">
                            <strong id="snCandidateName">–</strong>
                            <span>Passed: <span id="snCurrentRound">–</span></span>
                        </div>

                        <div class="row g-3">
                            <!-- Next Round -->
                            <div class="col-md-6">
                                <label class="form-label">Next Interview Round <span
                                        class="text-danger">*</span></label>
                                <select class="form-select" id="snRound">
                                    <option value="">Loading…</option>
                                </select>
                            </div>
                            <!-- Interviewer -->
                            <div class="col-md-6">
                                <label class="form-label">Interviewer <span class="text-danger">*</span></label>
                                <select class="form-select" id="snInterviewer">
                                    <option value="">Loading…</option>
                                </select>
                            </div>
                            <!-- Date & Time -->
                            <div class="col-md-6">
                                <label class="form-label">Date &amp; Time <span class="text-danger">*</span></label>
                                <input type="datetime-local" class="form-control" id="snDateTime" />
                            </div>
                            <!-- Mode -->
                            <div class="col-md-6">
                                <label class="form-label">Interview Mode <span class="text-danger">*</span></label>
                                <select class="form-select" id="snMode">
                                    <option value="In-Person">In-Person</option>
                                    <option value="Online">Online (Video Call)</option>
                                    <option value="Phone">Phone Call</option>
                                </select>
                            </div>
                            <!-- Meeting Link (Online only) -->
                            <div class="col-12" id="snMeetLinkDiv" style="display:none">
                                <label class="form-label">Meeting Link</label>
                                <input type="url" class="form-control" id="snMeetLink"
                                    placeholder="https://meet.google.com/..." />
                            </div>
                            <!-- Venue (non-Online) -->
                            <div class="col-12" id="snVenueDiv">
                                <label class="form-label">Venue / Location</label>
                                <input type="text" class="form-control" id="snVenue"
                                    placeholder="Conference Room A, 3rd Floor" />
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">
                            <i class="fas fa-times me-1"></i>Cancel
                        </button>
                        <button class="btn btn-primary" id="btnScheduleNext">
                            <i class="fas fa-calendar-check me-2"></i>Schedule Interview
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            /* ─── State ─── */
            var allInterviews = [];
            var allRoundTypes = [];
            var allInterviewers = [];
            var dtTable;
            var activeRound = 'all'; // 'all' or RoundOrder number (string)

            /* ─── Round icon map ─── */
            var ROUND_ICONS = ['fa-user', 'fa-laptop-code', 'fa-user-tie', 'fa-handshake', 'fa-star'];
            var ROUND_COLORS = ['#3b82f6', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444'];

            /* ══════════════════════════════════════
               Bootstrap & initial load
               ══════════════════════════════════════ */
            $(document).ready(function () {
                // Default datetime to tomorrow 10:00
                var tmr = new Date(); tmr.setDate(tmr.getDate() + 1); tmr.setHours(10, 0, 0);
                $('#snDateTime').val(tmr.toISOString().substr(0, 16));

                // Load round types + interviewers in parallel, then load interviews
                $.when(
                    $.get('../../Handlers/InterviewHandler.ashx?action=roundtypes', null, null, 'json'),
                    $.get('../../Handlers/InterviewHandler.ashx?action=interviewers', null, null, 'json')
                ).done(function (rtRes, ivRes) {
                    allRoundTypes = (rtRes[0].roundTypes || []);
                    allInterviewers = (ivRes[0].interviewers || []);
                    buildTabs();
                    populateSnDropdowns();
                    loadData();
                });

                /* ── Mode toggle in Schedule Next modal ── */
                $('#snMode').on('change', function () {
                    var m = $(this).val();
                    $('#snMeetLinkDiv').toggle(m === 'Online');
                    $('#snVenueDiv').toggle(m !== 'Online');
                });

                /* ── Result buttons ── */
                $('.resultBtn').on('click', function () {
                    var v = $(this).data('val');
                    $('.resultBtn')
                        .removeClass('btn-success btn-danger btn-warning')
                        .each(function () {
                            var dv = $(this).data('val');
                            $(this).addClass('btn-outline-' + (dv === 'Pass' ? 'success' : dv === 'Fail' ? 'danger' : 'warning'));
                        });
                    $(this).removeClass('btn-outline-success btn-outline-danger btn-outline-warning')
                        .addClass(v === 'Pass' ? 'btn-success' : v === 'Fail' ? 'btn-danger' : 'btn-warning');
                    $('#hfResult').val(v);
                });

                /* ── Save Result ── */
                $('#btnSaveResult').on('click', function () {
                    if (!$('#hfResult').val()) { showToast('Please select a result.', 'warning'); return; }
                    var payload = {
                        InterviewID: parseInt($('#hfInterviewID').val()),
                        Result: $('#hfResult').val(),
                        Feedback: $('#txtFeedback').val(),
                        Rating: parseInt($('#ddlRating').val()) || 0
                    };
                    $.ajax({
                        url: '../../Handlers/InterviewHandler.ashx?action=result',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(payload),
                        success: function (res) {
                            if (res.success) {
                                bootstrap.Modal.getInstance(document.getElementById('resultModal')).hide();
                                showToast('Interview result saved!', 'success');
                                loadData();
                            } else { showToast(res.message, 'error'); }
                        }
                    });
                });

                /* ── Schedule Next Round ── */
                $('#btnScheduleNext').on('click', function () {
                    var candId = parseInt($('#snCandidateID').val());
                    var roundId = parseInt($('#snRound').val());
                    var interId = parseInt($('#snInterviewer').val());
                    var dt = $('#snDateTime').val();
                    var mode = $('#snMode').val();
                    if (!candId || !roundId || !interId || !dt) {
                        showToast('Please fill all required fields.', 'warning'); return;
                    }
                    var payload = {
                        InterviewID: 0,
                        CandidateID: candId,
                        RoundTypeID: roundId,
                        InterviewerID: interId,
                        InterviewDate: dt + ':00',
                        InterviewMode: mode,
                        MeetingLink: $('#snMeetLink').val(),
                        Venue: $('#snVenue').val()
                    };
                    var $btn = $(this);
                    $btn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Scheduling…');
                    $.ajax({
                        url: '../../Handlers/InterviewHandler.ashx?action=save',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(payload),
                        success: function (res) {
                            $btn.prop('disabled', false).html('<i class="fas fa-calendar-check me-2"></i>Schedule Interview');
                            if (res.success) {
                                bootstrap.Modal.getInstance(document.getElementById('scheduleNextModal')).hide();
                                showToast('Next round scheduled successfully!', 'success');
                                loadData();
                            } else { showToast(res.message || 'Error scheduling interview.', 'error'); }
                        },
                        error: function () {
                            $btn.prop('disabled', false).html('<i class="fas fa-calendar-check me-2"></i>Schedule Interview');
                            showToast('Server error. Please try again.', 'error');
                        }
                    });
                });
            });

            /* ══════════════════════════════════════
               Build dynamic round tabs
               ══════════════════════════════════════ */
            function buildTabs() {
                var wrapper = $('#roundTabsWrapper');
                // clear all except the first "All Rounds" tab
                wrapper.find('.round-tab[data-round!="all"]').remove();
                allRoundTypes.forEach(function (rt, idx) {
                    var icon = ROUND_ICONS[idx] || 'fa-circle';
                    wrapper.append(
                        '<div class="round-tab" data-round="' + rt.RoundOrder + '" data-round-id="' + rt.RoundTypeID + '">' +
                        '  <i class="fas ' + icon + ' round-icon"></i>' + rt.RoundName +
                        '  <span class="tab-count" id="cnt' + rt.RoundOrder + '">0</span>' +
                        '</div>'
                    );
                });
                // Tab click handler
                $(document).on('click', '.round-tab', function () {
                    $('.round-tab').removeClass('active');
                    $(this).addClass('active');
                    activeRound = $(this).data('round').toString();
                    renderTable();
                });
            }

            /* ══════════════════════════════════════
               Populate Schedule-Next dropdowns
               ══════════════════════════════════════ */
            function populateSnDropdowns() {
                var $snRound = $('#snRound').empty().append('<option value="">Select Round</option>');
                allRoundTypes.forEach(function (rt) {
                    $snRound.append('<option value="' + rt.RoundTypeID + '">' + rt.RoundOrder + '. ' + rt.RoundName + '</option>');
                });

                var $snInter = $('#snInterviewer').empty().append('<option value="">Select Interviewer</option>');
                allInterviewers.forEach(function (u) {
                    $snInter.append('<option value="' + u.UserID + '">' + u.FullName + '</option>');
                });
            }

            /* ══════════════════════════════════════
               Load interviews from API
               ══════════════════════════════════════ */
            function loadData() {
                $.get('../../Handlers/InterviewHandler.ashx?action=list', function (data) {
                    allInterviews = data.interviews || [];
                    updateCounts();
                    renderTable();
                }, 'json');
            }

            /* ── Update tab badge counts ── */
            function updateCounts() {
                $('#cntAll').text(allInterviews.length);
                allRoundTypes.forEach(function (rt) {
                    var c = allInterviews.filter(function (iv) { return +iv.RoundOrder === +rt.RoundOrder; }).length;
                    $('#cnt' + rt.RoundOrder).text(c);
                });
            }

            /* ══════════════════════════════════════
               Render / refresh the DataTable
               ══════════════════════════════════════ */
            function renderTable() {
                var filtered = activeRound === 'all'
                    ? allInterviews
                    : allInterviews.filter(function (iv) { return iv.RoundOrder.toString() === activeRound; });

                if ($.fn.DataTable.isDataTable('#tblInterviews')) {
                    dtTable.destroy();
                }
                var tbody = $('#tbodyInterviews').empty();

                // Find max RoundOrder available
                var maxOrder = allRoundTypes.length > 0
                    ? Math.max.apply(null, allRoundTypes.map(function (r) { return +r.RoundOrder; }))
                    : 99;

                filtered.forEach(function (iv, idx) {
                    var roundOrder = parseInt(iv.RoundOrder) || 0;
                    var nextRtObj = allRoundTypes.find(function (r) { return parseInt(r.RoundOrder) === roundOrder + 1; });
                    var hasNextRound = !!nextRtObj;
                    var canScheduleNext = iv.Result === 'Pass' && hasNextRound;

                    /* ── Badges ── */
                    var resultBadge = iv.Result
                        ? '<span class="badge bg-' + (iv.Result === 'Pass' ? 'success' : iv.Result === 'Fail' ? 'danger' : 'warning') + '">' + iv.Result + '</span>'
                        : '<span class="text-muted">–</span>';

                    var statusBadge = '<span class="badge bg-' +
                        (iv.Status === 'Scheduled' ? 'info text-dark' : iv.Status === 'Completed' ? 'success' : 'secondary') +
                        '">' + iv.Status + '</span>';

                    var modeIcon = iv.InterviewMode === 'Online' ? 'fa-video' : iv.InterviewMode === 'Phone' ? 'fa-phone' : 'fa-building';
                    var modeBadge = '<span class="badge bg-light text-dark border"><i class="fas ' + modeIcon + ' me-1"></i>' + iv.InterviewMode + '</span>';

                    /* ── Round stepper dots ── */
                    var dots = '';
                    allRoundTypes.forEach(function (rt) {
                        var cls = parseInt(rt.RoundOrder) < roundOrder ? 'done'
                            : parseInt(rt.RoundOrder) === roundOrder ? 'active'
                                : '';
                        dots += '<span class="step-dot ' + cls + '" title="' + rt.RoundName + '"></span>';
                    });
                    var roundCell =
                        '<div>' +
                        '  <span class="badge bg-secondary mb-1">' + iv.RoundName + '</span>' +
                        '  <div class="round-stepper mt-1">' + dots + '</div>' +
                        '</div>';

                    /* ── Action buttons ── */
                    var actions = '';
                    if (iv.Status === 'Scheduled') {
                        actions += '<button class="btn btn-sm btn-primary btn-result me-1 mb-1"' +
                            ' data-id="' + iv.InterviewID + '"' +
                            ' data-cand="' + escHtml(iv.CandidateName) + '"' +
                            ' data-round="' + escHtml(iv.RoundName) + '">' +
                            '<i class="fas fa-clipboard-check me-1"></i>Update Result</button>';
                    }
                    if (canScheduleNext) {
                        actions += '<button class="btn-schedule-next mb-1"' +
                            ' data-candidate-id="' + iv.CandidateID + '"' +
                            ' data-candidate-name="' + escHtml(iv.CandidateName) + '"' +
                            ' data-current-round="' + escHtml(iv.RoundName) + '"' +
                            ' data-current-order="' + roundOrder + '"' +
                            ' data-next-round-id="' + nextRtObj.RoundTypeID + '"' +
                            ' data-next-round-order="' + nextRtObj.RoundOrder + '">' +
                            '<i class="fas fa-arrow-right me-1"></i>Schedule Next Round</button>';
                    }
                    if (!actions) {
                        actions = '<span class="text-muted" style="font-size:.8rem">–</span>';
                    }

                    /* ── Candidate cell ── */
                    var candCell =
                        '<div class="cand-cell">' +
                        '  <div class="cand-name">' + escHtml(iv.CandidateName) + '</div>' +
                        '  <div class="cand-job">' + escHtml(iv.JobTitle) + '</div>' +
                        '</div>';

                    tbody.append('<tr>' +
                        '<td>' + (idx + 1) + '</td>' +
                        '<td>' + candCell + '</td>' +
                        '<td>' + roundCell + '</td>' +
                        '<td>' + escHtml(iv.InterviewerName) + '</td>' +
                        '<td>' + formatDate(iv.InterviewDate) + '</td>' +
                        '<td>' + modeBadge + '</td>' +
                        '<td>' + statusBadge + '</td>' +
                        '<td>' + resultBadge + '</td>' +
                        '<td>' + actions + '</td>' +
                        '</tr>');
                });

                /* ── DataTable (re)init ── */
                dtTable = $('#tblInterviews').DataTable({
                    responsive: true,
                    order: [[4, 'desc']],
                    columnDefs: [{ orderable: false, targets: [8] }],
                    language: { emptyTable: '<div class="empty-tab"><i class="fas fa-calendar-times"></i>No interviews found for this round.</div>' }
                });
            }

            /* ══════════════════════════════════════
               Delegated click – Update Result modal
               ══════════════════════════════════════ */
            $(document).on('click', '.btn-result', function () {
                $('#hfInterviewID').val($(this).data('id'));
                $('#resultCandidateName').val($(this).data('cand'));
                $('#resultRound').val($(this).data('round'));
                $('#hfResult').val('');
                $('#txtFeedback').val('');
                $('#ddlRating').val('');
                $('.resultBtn')
                    .removeClass('btn-success btn-danger btn-warning')
                    .each(function () {
                        var v = $(this).data('val');
                        $(this).addClass('btn-outline-' + (v === 'Pass' ? 'success' : v === 'Fail' ? 'danger' : 'warning'));
                    });
                new bootstrap.Modal('#resultModal').show();
            });

            /* ══════════════════════════════════════
               Delegated click – Schedule Next modal
               ══════════════════════════════════════ */
            $(document).on('click', '.btn-schedule-next', function () {
                var $btn = $(this);
                // use .attr() for ID's to be safe and avoid jQuery type parsing issues where data is sometimes dropped
                var candId = $btn.attr('data-candidate-id');
                var candName = $btn.attr('data-candidate-name');
                var curRound = $btn.attr('data-current-round');
                var curOrder = parseInt($btn.attr('data-current-order'));
                var nextRoundId = $btn.attr('data-next-round-id');

                /* Pre-fill context banner */
                $('#snCandidateID').val(candId);
                $('#snCurrentRoundOrder').val(curOrder);
                $('#snCandidateName').text(candName);
                $('#snCurrentRound').text(curRound);

                /* Pre-select next round */
                $('#snRound').val(nextRoundId);

                /* Reset other fields */
                $('#snInterviewer').val('');
                $('#snMode').val('In-Person').trigger('change');
                $('#snMeetLink').val('');
                $('#snVenue').val('');

                // Reset datetime to tomorrow 10:00
                var tmr = new Date(); tmr.setDate(tmr.getDate() + 1); tmr.setHours(10, 0, 0);
                $('#snDateTime').val(tmr.toISOString().substr(0, 16));

                new bootstrap.Modal('#scheduleNextModal').show();
            });

            /* ══════════════════════════════════════
               Helpers
               ══════════════════════════════════════ */
            function formatDate(raw) {
                if (!raw) return '–';
                var d = new Date(raw);
                return isNaN(d) ? raw : d.toLocaleString('en-IN', { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
            }

            function escHtml(str) {
                if (!str) return '';
                return String(str).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
            }
        </script>
    </asp:Content>