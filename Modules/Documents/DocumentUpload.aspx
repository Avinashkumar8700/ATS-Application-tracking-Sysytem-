<%@ Page Title="Document Upload" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="DocumentUpload.aspx.cs" Inherits="Modules_Documents_DocumentUpload" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-folder-open me-2 text-primary"></i>Document Upload
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2>Document Upload</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Documents</li>
                    </ol>
                </nav>
            </div>
            <div>
                <select class="form-select" id="ddlCandidateFilter" style="width:260px">
                    <option value="">-- Select Candidate --</option>
                </select>
            </div>
        </div>

        <div id="documentPanel" style="display:none">
            <!-- Candidate Info Banner -->
            <div class="ats-card mb-3" style="background:linear-gradient(135deg,#0f172a,#1e293b);border:none;">
                <div class="card-body d-flex align-items-center gap-3 py-3">
                    <div style="width:52px;height:52px;background:#2563eb;border-radius:50%;display:flex;align-items:center;justify-content:center;color:#fff;font-size:1.2rem;font-weight:700;"
                        id="docCandAvatar">?</div>
                    <div>
                        <div class="fw-700 text-white" id="docCandName">–</div>
                        <div class="text-white-50" style="font-size:.8rem" id="docCandJob">–</div>
                    </div>
                    <div class="ms-auto">
                        <span id="docVerifiedBadge" class="badge bg-warning">Documents Pending</span>
                    </div>
                </div>
            </div>

            <!-- Document Upload Grid -->
            <div class="row g-3" id="docGrid"></div>
        </div>

        <div id="noCandidateMsg" class="text-center py-5">
            <i class="fas fa-user-circle fa-4x text-muted mb-3"></i>
            <div class="text-muted">Select a candidate to view and manage their documents.</div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var docTypes = [
                { id: 1, name: 'Aadhaar Card', icon: 'fa-id-card', accept: '.pdf,.jpg,.png' },
                { id: 2, name: 'PAN Card', icon: 'fa-credit-card', accept: '.pdf,.jpg,.png' },
                { id: 3, name: 'Education Certificates', icon: 'fa-graduation-cap', accept: '.pdf,.jpg,.png' },
                { id: 4, name: 'Experience Letters', icon: 'fa-briefcase', accept: '.pdf' },
                { id: 5, name: 'Photograph', icon: 'fa-portrait', accept: '.jpg,.jpeg,.png' },
                { id: 6, name: 'Bank Details', icon: 'fa-university', accept: '.pdf,.jpg,.png' }
            ];
            var selectedCandID = null;
            var uploadedDocs = [];

            $(document).ready(function () {
                // Load candidates who are in PreOffer stage
                $.get('../../Handlers/CandidateHandler.ashx?action=list', function (data) {
                    (data.candidates || []).forEach(function (c) {
                        $('#ddlCandidateFilter').append('<option value="' + c.CandidateID + '">' + c.FullName + ' – ' + c.JobTitle + '</option>');
                    });
                }, 'json');

                $('#ddlCandidateFilter').on('change', function () {
                    selectedCandID = $(this).val();
                    if (!selectedCandID) { $('#documentPanel').hide(); $('#noCandidateMsg').show(); return; }
                    loadCandidateDocPanel(selectedCandID);
                });
            });

            function loadCandidateDocPanel(candId) {
                $.get('../../Handlers/CandidateHandler.ashx?action=get&id=' + candId, function (data) {
                    if (!data.success) return;
                    var c = data.candidate;
                    var initials = c.FullName.split(' ').map(function (n) { return n[0]; }).join('').substr(0, 2).toUpperCase();
                    $('#docCandAvatar').text(initials);
                    $('#docCandName').text(c.FullName);
                    $('#docCandJob').text('Candidate ID: ' + c.CandidateID);
                    $('#noCandidateMsg').hide();
                    $('#documentPanel').show();
                }, 'json');

                // Load existing documents
                $.get('../../Handlers/DocumentHandler.ashx?action=list&candidateId=' + candId, function (data) {
                    uploadedDocs = data.documents || [];
                    renderDocGrid();
                }, 'json');
            }

            function renderDocGrid() {
                var grid = $('#docGrid').empty();
                docTypes.forEach(function (dt) {
                    var existing = uploadedDocs.find(function (d) { return d.DocTypeID == dt.id; });
                    var statusBadge = existing
                        ? '<span class="badge bg-' + (existing.VerificationStatus === 'Verified' ? 'success' : existing.VerificationStatus === 'Rejected' ? 'danger' : 'warning') + '">' + existing.VerificationStatus + '</span>'
                        : '<span class="badge bg-secondary">Not Uploaded</span>';
                    var uploadBtn = existing
                        ? '<div class="d-flex gap-2 mt-2">' +
                        '<a href="#" class="btn btn-sm btn-outline-primary"><i class="fas fa-eye me-1"></i>View</a>' +
                        (existing.VerificationStatus === 'Pending' ? '<button class="btn btn-sm btn-success btnVerify" data-docid="' + existing.DocumentID + '"><i class="fas fa-check me-1"></i>Verify</button>' : '') +
                        '</div>'
                        : '<div class="mt-2"><label class="btn btn-sm btn-outline-primary w-100"><i class="fas fa-upload me-1"></i>Upload<input type="file" class="d-none fileDocUpload" data-doctypeid="' + dt.id + '" accept="' + dt.accept + '" /></label></div>';

                    grid.append('<div class="col-md-4"><div class="ats-card h-100"><div class="card-body">' +
                        '<div class="d-flex align-items-center gap-2 mb-2">' +
                        '<div style="width:36px;height:36px;background:#dbeafe;border-radius:8px;display:flex;align-items:center;justify-content:center;color:#2563eb;"><i class="fas ' + dt.icon + '"></i></div>' +
                        '<div><div class="fw-700" style="font-size:.85rem">' + dt.name + '</div>' + statusBadge + '</div></div>' +
                        (existing ? '<div class="text-muted" style="font-size:.75rem">Uploaded: ' + new Date(existing.UploadedDate).toLocaleDateString('en-IN') + '</div>' : '') +
                        uploadBtn + '</div></div></div>');
                });

                // File upload handler
                $(document).off('change', '.fileDocUpload').on('change', '.fileDocUpload', function () {
                    var docTypeId = $(this).data('doctypeid');
                    var file = this.files[0];
                    if (!file || !selectedCandID) return;
                    var formData = new FormData();
                    formData.append('file', file);
                    formData.append('CandidateID', selectedCandID);
                    formData.append('DocTypeID', docTypeId);
                    $.ajax({
                        url: '../../Handlers/DocumentHandler.ashx?action=upload',
                        type: 'POST', data: formData, processData: false, contentType: false,
                        success: function (res) {
                            try { res = typeof res === 'string' ? JSON.parse(res) : res; } catch (e) { }
                            if (res.success) { showToast('Document uploaded!', 'success'); loadCandidateDocPanel(selectedCandID); }
                            else { showToast(res.message || 'Upload failed.', 'error'); }
                        }
                    });
                });

                $(document).off('click', '.btnVerify').on('click', '.btnVerify', function () {
                    var docId = $(this).data('docid');
                    $.get('../../Handlers/DocumentHandler.ashx?action=verify&docId=' + docId + '&status=Verified', function (res) {
                        if (res.success) { showToast('Document verified!', 'success'); loadCandidateDocPanel(selectedCandID); }
                    }, 'json');
                });
            }
        </script>
    </asp:Content>
