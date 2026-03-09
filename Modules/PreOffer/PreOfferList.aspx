<%@ Page Title="Pre-Offer Letter" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="PreOfferList.aspx.cs" Inherits="Modules_PreOffer_PreOfferList" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-file-contract me-2 text-primary"></i>Pre-Offer Letter
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Pre-Offer Letters</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Pre-Offer</li>
                    </ol>
                </nav>
            </div>
        </div>

        <!-- Candidates ready for Pre-Offer -->
        <div class="row g-3 mb-3" id="preOfferCards">
            <div class="col-12 text-muted text-center py-3">Loading selected candidates...</div>
        </div>

        <!-- Pre-offers table -->
        <div class="ats-card">
            <div class="card-header">
                <h6 class="card-title"><i class="fas fa-list text-primary"></i>Pre-Offer Records</h6>
            </div>
            <div class="card-body p-0">
                <div class="px-3 pt-3">
                    <table id="tblPreOffers" class="table table-hover w-100">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Candidate</th>
                                <th>Job Title</th>
                                <th>Final Salary</th>
                                <th>Joining Date</th>
                                <th>Reporting Manager</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyPreOffers"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Pre-Offer Form Modal -->
        <div class="modal fade" id="preOfferModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-file-contract me-2"></i>Prepare Pre-Offer Letter</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" id="hfPreOfferID" value="0" />
                        <input type="hidden" id="hfPreOfferCandID" />
                        <input type="hidden" id="hfPreOfferJobReqID" />
                        <div class="row g-3">
                            <div class="col-md-6"><label class="form-label">Candidate Name</label>
                                <input type="text" class="form-control" id="poName" readonly />
                            </div>
                            <div class="col-md-6"><label class="form-label">Job Title</label>
                                <input type="text" class="form-control" id="poJobTitle" />
                            </div>
                            <div class="col-md-6"><label class="form-label">Final Salary (₹) <span
                                        class="text-danger">*</span></label>
                                <input type="number" class="form-control" id="poSalary" required />
                            </div>
                            <div class="col-md-6"><label class="form-label">Joining Date <span
                                        class="text-danger">*</span></label>
                                <input type="date" class="form-control" id="poJoiningDate" required />
                            </div>
                            <div class="col-md-6"><label class="form-label">Department</label>
                                <input type="text" class="form-control" id="poDept" />
                            </div>
                            <div class="col-md-6"><label class="form-label">Reporting Manager</label>
                                <input type="text" class="form-control" id="poReportMgr" />
                            </div>
                            <div class="col-12"><label class="form-label">Work Location</label>
                                <input type="text" class="form-control" id="poLocation"
                                    placeholder="Office address / Remote" />
                            </div>
                            <div class="col-12"><label class="form-label">Additional Benefits</label>
                                <textarea class="form-control" id="poBenefits" rows="3"
                                    placeholder="Health insurance, PF, gratuity, bonuses..."></textarea>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button class="btn btn-primary" id="btnSavePreOffer"><i class="fas fa-save me-1"></i>Prepare
                            Pre-Offer</button>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var poTable;
            $(document).ready(function () {
                loadSelectedCandidates();
                loadPreOffers();

                $('#btnSavePreOffer').on('click', function () {
                    var payload = {
                        PreOfferID: parseInt($('#hfPreOfferID').val()),
                        CandidateID: parseInt($('#hfPreOfferCandID').val()),
                        JobReqID: parseInt($('#hfPreOfferJobReqID').val()) || 0,
                        FinalSalary: parseFloat($('#poSalary').val()),
                        JoiningDate: $('#poJoiningDate').val(),
                        ReportingMgr: $('#poReportMgr').val(),
                        JobTitle: $('#poJobTitle').val(),
                        Department: $('#poDept').val(),
                        WorkLocation: $('#poLocation').val(),
                        AdditionalBenefits: $('#poBenefits').val()
                    };
                    if (!payload.FinalSalary || !payload.JoiningDate) { showToast('Salary and joining date are required.', 'warning'); return; }
                    $.ajax({
                        url: '../../Handlers/PreOfferHandler.ashx?action=save',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(payload),
                        success: function (res) {
                            if (res.success) {
                                bootstrap.Modal.getInstance(document.getElementById('preOfferModal')).hide();
                                showToast('Pre-offer prepared!', 'success');
                                loadSelectedCandidates(); loadPreOffers();
                            } else { showToast(res.message, 'error'); }
                        }
                    });
                });
            });

            function loadSelectedCandidates() {
                $.get('../../Handlers/CandidateHandler.ashx?action=list&status=Selected', function (data) {
                    var container = $('#preOfferCards').empty();
                    var cands = (data.candidates || []).filter(function (c) { return c.Stage !== 'PreOffer' && c.Stage !== 'DocumentUpload' && c.Stage !== 'OfferSent' && c.Stage !== 'Hired'; });
                    if (cands.length === 0) {
                        container.html('<div class="col-12"><div class="alert alert-info">No candidates awaiting pre-offer. Candidates need to pass all interview rounds first.</div></div>');
                        return;
                    }
                    cands.forEach(function (c) {
                        container.append('<div class="col-md-4"><div class="ats-card">' +
                            '<div class="card-body">' +
                            '<div class="d-flex align-items-center gap-2 mb-2">' +
                            '<div style="width:40px;height:40px;background:#dbeafe;border-radius:50%;display:flex;align-items:center;justify-content:center;color:#2563eb;font-weight:700;">' + c.FullName.charAt(0) + '</div>' +
                            '<div><div class="fw-700">' + c.FullName + '</div><div class="text-muted" style="font-size:.78rem">' + c.JobTitle + '</div></div></div>' +
                            '<div style="font-size:.78rem" class="mb-1"><i class="fas fa-money-bill me-1 text-muted"></i>Expected: ₹' + parseInt(c.ExpectedSalary || 0).toLocaleString('en-IN') + '</div>' +
                            '<div style="font-size:.78rem" class="mb-2"><i class="fas fa-clock me-1 text-muted"></i>' + (c.ExperienceYears || 0) + ' years exp.</div>' +
                            '<button class="btn btn-sm btn-primary btnPrepareOffer w-100" data-id="' + c.CandidateID + '" data-name="' + c.FullName + '" data-job="' + c.JobTitle + '" data-expected="' + (c.ExpectedSalary || 0) + '">' +
                            '<i class="fas fa-file-contract me-1"></i>Prepare Pre-Offer</button>' +
                            '</div></div></div>');
                    });
                }, 'json');
            }

            function loadPreOffers() {
                $.get('../../Handlers/PreOfferHandler.ashx?action=list', function (data) {
                    var tbody = $('#tbodyPreOffers').empty();
                    var i = 1;
                    (data.preoffers || []).forEach(function (p) {
                        var statusBadge = '<span class="badge bg-' + (p.CandidateStatus === 'Accepted' ? 'success' : p.CandidateStatus === 'Rejected' ? 'danger' : 'warning') + '">' + p.CandidateStatus + '</span>';
                        tbody.append('<tr>' +
                            '<td>' + i++ + '</td><td><strong>' + p.CandidateName + '</strong></td><td>' + p.JobTitle +
                            '</td><td>₹' + parseInt(p.FinalSalary).toLocaleString('en-IN') +
                            '</td><td>' + new Date(p.JoiningDate).toLocaleDateString('en-IN') +
                            '</td><td>' + (p.ReportingMgr || '–') + '</td><td>' + statusBadge + '</td>' +
                            '<td><button class="btn btn-sm btn-outline-success btnStatusUpdate" data-id="' + p.PreOfferID + '" data-status="Accepted">Accept</button> ' +
                            '<button class="btn btn-sm btn-outline-danger btnStatusUpdate" data-id="' + p.PreOfferID + '" data-status="Rejected">Reject</button></td></tr>');
                    });
                    if ($.fn.DataTable.isDataTable('#tblPreOffers')) poTable.destroy();
                    poTable = $('#tblPreOffers').DataTable({ responsive: true });
                }, 'json');
            }

            $(document).on('click', '.btnPrepareOffer', function () {
                $('#hfPreOfferCandID').val($(this).data('id'));
                $('#hfPreOfferID').val(0);
                $('#poName').val($(this).data('name'));
                $('#poJobTitle').val($(this).data('job'));
                $('#poSalary').val($(this).data('expected'));
                var d = new Date(); d.setDate(d.getDate() + 30);
                $('#poJoiningDate').val(d.toISOString().substr(0, 10));
                new bootstrap.Modal('#preOfferModal').show();
            });

            $(document).on('click', '.btnStatusUpdate', function () {
                var id = $(this).data('id'); var status = $(this).data('status');
                if (!confirm('Mark as ' + status + '?')) return;
                $.get('../../Handlers/PreOfferHandler.ashx?action=status&id=' + id + '&status=' + status, function (res) {
                    if (res.success) { showToast('Status updated!', 'success'); loadPreOffers(); }
                }, 'json');
            });
        </script>
    </asp:Content>
