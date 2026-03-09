<%@ Page Title="Offer Letters" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="OfferLetterList.aspx.cs" Inherits="Modules_OfferLetter_OfferLetterList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-envelope-open-text me-2 text-primary"></i>Offer Letters
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Final Offer Letters</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Offer Letters</li>
                    </ol>
                </nav>
            </div>
        </div>

        <!-- Status Pipeline -->
        <div class="pipeline-stages mb-3">
            <span class="pipeline-stage active" data-status="All">All</span>
            <span class="pipeline-stage" data-status="Draft">Draft</span>
            <span class="pipeline-stage" data-status="Sent">Sent</span>
            <span class="pipeline-stage" data-status="Accepted">Accepted</span>
            <span class="pipeline-stage" data-status="Rejected">Rejected</span>
        </div>

        <!-- Generate from pre-offer candidates -->
        <div class="ats-card mb-3">
            <div class="card-header">
                <h6 class="card-title"><i class="fas fa-plus-circle text-primary"></i>Generate Offer Letter</h6>
                <small class="text-muted">For candidates with accepted pre-offers</small>
            </div>
            <div class="card-body">
                <div class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label">Select Candidate (Pre-Offer Accepted)</label>
                        <select class="form-select" id="ddlGenCandidate">
                            <option value="">-- Select Candidate --</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">Offer Expiry Date</label>
                        <input type="date" class="form-control" id="dtExpiry" />
                    </div>
                    <div class="col-md-4">
                        <button class="btn btn-primary" id="btnGenerate">
                            <i class="fas fa-file-alt me-2"></i>Generate Offer Letter
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Offer Letters Table -->
        <div class="ats-card">
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblOffers" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Offer No</th>
                                <th>Candidate</th>
                                <th>Job Title</th>
                                <th>Final Salary</th>
                                <th>Joining Date</th>
                                <th>Offer Date</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyOffers"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Offer Letter Preview Modal -->
        <div class="modal fade" id="offerPreviewModal" tabindex="-1">
            <div class="modal-dialog modal-xl">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-file-alt me-2"></i>Offer Letter Preview</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body" id="offerPreviewBody">
                        <!-- Offer Letter Template -->
                        <div class="offer-letter-paper" id="offerLetterContent">
                            <div class="offer-letter-header d-flex justify-content-between align-items-start">
                                <div>
                                    <h2 class="fw-800 mb-1" style="color:#2563eb">ATS Corp</h2>
                                    <p class="text-muted mb-0" style="font-size:.85rem">123 Business Park, Tech City –
                                        400001</p>
                                    <p class="text-muted mb-0" style="font-size:.85rem">hr@atscorp.com | +91-22-12345678
                                    </p>
                                </div>
                                <div class="text-end">
                                    <div class="fw-700">Offer Letter</div>
                                    <div id="olLetterNo" class="text-muted" style="font-size:.85rem"></div>
                                    <div id="olOfferDate" class="text-muted" style="font-size:.85rem"></div>
                                </div>
                            </div>
                            <div class="mb-4">
                                <p>Dear <strong id="olCandName"></strong>,</p>
                                <p>We are delighted to extend this offer of employment with <strong>ATS Corp</strong>.
                                    Following successful completion of our selection process, we are pleased to offer
                                    you the position of:</p>
                                <div class="row g-3 mb-3"
                                    style="background:#f8fafc;border-radius:8px;padding:1rem;margin:0">
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">POSITION</div>
                                        <div class="fw-700" id="olJobTitle">–</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">DEPARTMENT</div>
                                        <div class="fw-700" id="olDept">–</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">ANNUAL SALARY (CTC)</div>
                                        <div class="fw-700" id="olSalary">–</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">JOINING DATE</div>
                                        <div class="fw-700" id="olJoining">–</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">REPORTING TO</div>
                                        <div class="fw-700" id="olReporting">–</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="text-muted" style="font-size:.78rem">WORK LOCATION</div>
                                        <div class="fw-700" id="olLocation">–</div>
                                    </div>
                                </div>
                                <p>This offer is subject to satisfactory verification of your qualifications,
                                    references, and background checks. Please confirm your acceptance of this offer by
                                    signing and returning a copy of this letter.</p>
                                <p>We look forward to welcoming you to our team!</p>
                            </div>
                            <div class="offer-letter-footer">
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="fw-700 mb-1">Authorized Signatory</div>
                                        <div
                                            style="border-top:2px solid #e2e8f0;padding-top:.5rem;margin-top:2rem;width:200px">
                                            <div class="fw-600">HR Manager</div>
                                            <div class="text-muted" style="font-size:.8rem">ATS Corp</div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="fw-700 mb-1">Candidate Acceptance</div>
                                        <div
                                            style="border-top:2px solid #e2e8f0;padding-top:.5rem;margin-top:2rem;width:200px">
                                            <div class="fw-600" id="olCandNameSign">–</div>
                                            <div class="text-muted" style="font-size:.8rem">Date: ___________</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer no-print">
                        <input type="hidden" id="hfOfferID" />
                        <button class="btn btn-outline-secondary" data-bs-dismiss="modal">Close</button>
                        <button class="btn btn-info" onclick="window.print()"><i class="fas fa-print me-1"></i>Print /
                            PDF</button>
                        <button class="btn btn-success" id="btnMarkSent"><i class="fas fa-paper-plane me-1"></i>Mark as
                            Sent</button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var ofTable; var allOffers = [];

            $(document).ready(function () {
                loadOffers();

                // Load pre-offer accepted candidates for generate dropdown
                $.get('../../Handlers/PreOfferHandler.ashx?action=list', function (data) {
                    (data.preoffers || []).filter(function (p) { return p.CandidateStatus === 'Accepted'; }).forEach(function (p) {
                        $('#ddlGenCandidate').append('<option value="' + p.PreOfferID + '" data-name="' + p.CandidateName + '">' + p.CandidateName + ' – ' + p.JobTitle + '</option>');
                    });
                }, 'json');

                // Set default expiry
                var exp = new Date(); exp.setDate(exp.getDate() + 14);
                $('#dtExpiry').val(exp.toISOString().substr(0, 10));

                $('#btnGenerate').on('click', function () {
                    var preOfferId = $('#ddlGenCandidate').val();
                    if (!preOfferId) { showToast('Please select a candidate.', 'warning'); return; }
                    $.ajax({
                        url: '../../Handlers/OfferLetterHandler.ashx?action=generate',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify({ PreOfferID: parseInt(preOfferId), ExpiryDate: $('#dtExpiry').val() }),
                        success: function (res) {
                            if (res.success) { showToast('Offer letter generated!', 'success'); loadOffers(); }
                            else { showToast(res.message, 'error'); }
                        }
                    });
                });

                $('#btnMarkSent').on('click', function () {
                    var id = $('#hfOfferID').val();
                    $.get('../../Handlers/OfferLetterHandler.ashx?action=status&id=' + id + '&status=Sent', function (res) {
                        if (res.success) {
                            bootstrap.Modal.getInstance(document.getElementById('offerPreviewModal')).hide();
                            showToast('Offer marked as Sent!', 'success'); loadOffers();
                        }
                    }, 'json');
                });

                $('.pipeline-stage').on('click', function () {
                    $('.pipeline-stage').removeClass('active'); $(this).addClass('active');
                    var s = $(this).data('status');
                    ofTable.column(7).search(s === 'All' ? '' : '^' + s + '$', s !== 'All', false).draw();
                });
            });

            function loadOffers() {
                $.get('../../Handlers/OfferLetterHandler.ashx?action=list', function (data) {
                    allOffers = data.offers || [];
                    var tbody = $('#tbodyOffers').empty();
                    var i = 1;
                    allOffers.forEach(function (o) {
                        var statusBadge = '<span class="badge bg-' + (o.OfferStatus === 'Accepted' ? 'success' : o.OfferStatus === 'Rejected' ? 'danger' : o.OfferStatus === 'Sent' ? 'info text-dark' : o.OfferStatus === 'Draft' ? 'secondary' : 'warning') + '">' + o.OfferStatus + '</span>';
                        tbody.append('<tr>' +
                            '<td>' + i++ + '</td>' +
                            '<td><code>' + o.OfferLetterNo + '</code></td>' +
                            '<td><strong>' + o.CandidateName + '</strong></td>' +
                            '<td>' + o.JobTitle + '</td>' +
                            '<td>₹' + parseInt(o.FinalSalary).toLocaleString('en-IN') + ' p.a.</td>' +
                            '<td>' + new Date(o.JoiningDate).toLocaleDateString('en-IN') + '</td>' +
                            '<td>' + new Date(o.OfferDate).toLocaleDateString('en-IN') + '</td>' +
                            '<td>' + statusBadge + '</td>' +
                            '<td>' +
                            '<button class="btn btn-sm btn-primary btnPreview" data-id="' + o.OfferLetterID + '"><i class="fas fa-eye me-1"></i>View</button> ' +
                            (o.OfferStatus === 'Sent' ? '<button class="btn btn-sm btn-success btnAccept" data-id="' + o.OfferLetterID + '">Accept</button> <button class="btn btn-sm btn-danger btnReject" data-id="' + o.OfferLetterID + '">Reject</button>' : '') +
                            '</td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblOffers')) ofTable.destroy();
                    ofTable = $('#tblOffers').DataTable({ responsive: true, order: [[6, 'desc']], columnDefs: [{ orderable: false, targets: [8] }] });
                }, 'json');
            }

            $(document).on('click', '.btnPreview', function () {
                var id = $(this).data('id');
                var o = allOffers.find(function (x) { return x.OfferLetterID == id; });
                if (!o) return;
                $('#hfOfferID').val(id);
                $('#olLetterNo').text('Ref: ' + o.OfferLetterNo);
                $('#olOfferDate').text('Date: ' + new Date(o.OfferDate).toLocaleDateString('en-IN'));
                $('#olCandName, #olCandNameSign').text(o.CandidateName);
                $('#olJobTitle').text(o.JobTitle);
                $('#olDept').text(o.DepartmentName || '–');
                $('#olSalary').text('₹' + parseInt(o.FinalSalary).toLocaleString('en-IN') + ' per annum');
                $('#olJoining').text(new Date(o.JoiningDate).toLocaleDateString('en-IN'));
                $('#olReporting').text(o.ReportingMgr || '–');
                $('#olLocation').text(o.WorkLocation || '–');
                new bootstrap.Modal('#offerPreviewModal').show();
            });

            $(document).on('click', '.btnAccept', function () {
                $.get('../../Handlers/OfferLetterHandler.ashx?action=status&id=' + $(this).data('id') + '&status=Accepted', function (res) {
                    if (res.success) { showToast('Offer accepted!', 'success'); loadOffers(); }
                }, 'json');
            });
            $(document).on('click', '.btnReject', function () {
                $.get('../../Handlers/OfferLetterHandler.ashx?action=status&id=' + $(this).data('id') + '&status=Rejected', function (res) {
                    if (res.success) { showToast('Offer rejected.', 'success'); loadOffers(); }
                }, 'json');
            });
        </script>
    </asp:Content>
