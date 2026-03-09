<%@ Page Title="Add Candidate" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="CandidateForm.aspx.cs" Inherits="Modules_Candidates_CandidateForm" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-user-plus me-2 text-primary"></i>Add Candidate
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2 id="pageHeading">Add Candidate</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="CandidateList.aspx">Candidates</a></li>
                        <li class="breadcrumb-item active">Form</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-8">
                <!-- Resume Upload Zone -->
                <div class="ats-card mb-3">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-file-pdf text-primary"></i>Resume Upload <span
                                class="ocr-badge ms-2">AI OCR</span></h6>
                        <small class="text-muted">Upload resume to auto-fill candidate details</small>
                    </div>
                    <div class="card-body">
                        <div class="upload-zone" id="resumeDropZone">
                            <i class="fas fa-cloud-upload-alt"></i>
                            <div class="upload-text">Drag & drop resume here or <span
                                    class="upload-browse">browse</span></div>
                            <div class="upload-text mt-1"><small>Supports PDF, DOCX (max 5MB)</small></div>
                            <input type="file" id="fileResume" accept=".pdf,.doc,.docx" style="display:none" />
                        </div>
                        <div id="ocrProgress" style="display:none;" class="mt-3">
                            <div class="d-flex align-items-center gap-2 mb-2">
                                <div class="spinner-border spinner-border-sm text-primary"></div>
                                <span style="font-size:.85rem">Parsing resume with AI OCR...</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar progress-bar-striped progress-bar-animated" style="width:100%">
                                </div>
                            </div>
                        </div>
                        <div id="ocrResult" style="display:none;" class="mt-2">
                            <span class="badge bg-success"><i class="fas fa-check me-1"></i>Resume parsed – form
                                auto-filled!</span>
                        </div>
                    </div>
                </div>

                <!-- Candidate Form -->
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-user text-primary"></i>Candidate Information</h6>
                    </div>
                    <div class="card-body">
                        <input type="hidden" id="hfCandidateID" value="0" />
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Full Name <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="txtFullName"
                                    placeholder="Enter candidate full name" required />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Email <span class="text-danger">*</span></label>
                                <input type="email" class="form-control" id="txtEmail" placeholder="candidate@email.com"
                                    required />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Phone</label>
                                <input type="tel" class="form-control" id="txtPhone" placeholder="+91 9876543210" />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Experience (years)</label>
                                <input type="number" class="form-control" id="txtExperience" min="0" step="0.5"
                                    value="0" />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Candidate Source</label>
                                <select class="form-select" id="ddlSource">
                                    <option value="">Select Source</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Current Company</label>
                                <input type="text" class="form-control" id="txtCurrentCompany"
                                    placeholder="Current employer" />
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Current Salary (₹)</label>
                                <input type="number" class="form-control" id="txtCurrentSalary"
                                    placeholder="Current CTC" />
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Expected Salary (₹)</label>
                                <input type="number" class="form-control" id="txtExpectedSalary"
                                    placeholder="Expected CTC" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">Skills <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="txtSkills"
                                    placeholder="e.g. .NET, C#, SQL Server, JavaScript, Angular" required />
                                <small class="text-muted">Comma-separated skills</small>
                            </div>
                            <div class="col-12">
                                <label class="form-label">Education</label>
                                <input type="text" class="form-control" id="txtEducation"
                                    placeholder="e.g. B.E. Computer Science, XYZ University (2020)" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">Job Requirement <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlJobReq" required>
                                    <option value="">Select Job Requirement</option>
                                </select>
                            </div>
                        </div>
                        <div class="mt-4 d-flex gap-2">
                            <button class="btn btn-primary" id="btnSave">
                                <i class="fas fa-save me-2"></i>Save Candidate
                            </button>
                            <a class="btn btn-outline-secondary" href="CandidateList.aspx">
                                <i class="fas fa-arrow-left me-2"></i>Cancel
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-magic text-primary"></i>OCR Features</h6>
                    </div>
                    <div class="card-body">
                        <div class="mb-2" style="font-size:.83rem">After uploading a resume, our AI will automatically
                            extract:</div>
                        <ul style="font-size:.82rem; padding-left:1.2rem">
                            <li>Full Name &amp; Contact Info</li>
                            <li>Skills &amp; Technologies</li>
                            <li>Work Experience</li>
                            <li>Education Details</li>
                            <li>Current &amp; Expected Salary</li>
                        </ul>
                        <div class="alert alert-info p-2 mt-2" style="font-size:.78rem">
                            <i class="fas fa-info-circle me-1"></i>
                            Demo mode: upload any PDF and sample data will auto-fill to demonstrate the feature.
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            var _uploadedFileName = null; // holds server-saved filename after upload

            $(document).ready(function () {
                // ── Load dropdowns ──────────────────────────────────────────────
                $.get('../../Handlers/JobRequirementHandler.ashx?action=list&status=Approved', function (data) {
                    (data.requirements || []).forEach(function (r) {
                        $('#ddlJobReq').append('<option value="' + r.JobReqID + '">' + r.JobTitle + ' (' + r.DepartmentName + ')</option>');
                    });
                }, 'json');

                $.get('../../Handlers/CandidateHandler.ashx?action=sources', function (data) {
                    (data.sources || []).forEach(function (s) {
                        $('#ddlSource').append('<option value="' + s.SourceID + '">' + s.SourceName + '</option>');
                    });
                }, 'json');

                // ── Edit mode ───────────────────────────────────────────────────
                var id = new URLSearchParams(window.location.search).get('id');
                if (id) {
                    $('#hfCandidateID').val(id);
                    $('#pageHeading').text('Edit Candidate');
                    $.get('../../Handlers/CandidateHandler.ashx?action=get&id=' + id, function (data) {
                        if (data.success) {
                            var c = data.candidate;
                            $('#txtFullName').val(c.FullName);
                            $('#txtEmail').val(c.Email);
                            $('#txtPhone').val(c.Phone);
                            $('#txtExperience').val(c.ExperienceYears);
                            $('#txtCurrentCompany').val(c.CurrentCompany);
                            $('#txtCurrentSalary').val(c.CurrentSalary);
                            $('#txtExpectedSalary').val(c.ExpectedSalary);
                            $('#txtSkills').val(c.Skills);
                            $('#txtEducation').val(c.Education);
                            $('#ddlSource').val(c.SourceID);
                            $('#ddlJobReq').val(c.JobReqID);
                        }
                    }, 'json');
                }

                // ── Resume drop zone ─────────────────────────────────────────────
                $('#resumeDropZone').on('click', function () { $('#fileResume').click(); });

                $('#resumeDropZone').on('dragover', function (e) { e.preventDefault(); $(this).addClass('drag-over'); });
                $('#resumeDropZone').on('dragleave', function () { $(this).removeClass('drag-over'); });
                $('#resumeDropZone').on('drop', function (e) {
                    e.preventDefault();
                    $(this).removeClass('drag-over');
                    var file = e.originalEvent.dataTransfer.files[0];
                    if (file) uploadResume(file);
                });

                $('#fileResume').on('change', function () {
                    if (this.files[0]) uploadResume(this.files[0]);
                });

                // ── Save candidate ───────────────────────────────────────────────
                $('#btnSave').on('click', function () {
                    var required = { txtFullName: 'Full Name', txtEmail: 'Email', txtSkills: 'Skills', ddlJobReq: 'Job Requirement' };
                    var valid = true;
                    $.each(required, function (fid) {
                        var el = $('#' + fid);
                        if (!el.val() || !el.val().trim()) { el.addClass('is-invalid'); valid = false; }
                        else el.removeClass('is-invalid');
                    });
                    if (!valid) { showToast('Please fill all required fields.', 'warning'); return; }

                    var payload = {
                        CandidateID: parseInt($('#hfCandidateID').val()),
                        JobReqID: parseInt($('#ddlJobReq').val()),
                        SourceID: $('#ddlSource').val() ? parseInt($('#ddlSource').val()) : null,
                        FullName: $('#txtFullName').val(),
                        Email: $('#txtEmail').val(),
                        Phone: $('#txtPhone').val(),
                        ExperienceYears: parseFloat($('#txtExperience').val()) || 0,
                        CurrentCompany: $('#txtCurrentCompany').val(),
                        CurrentSalary: parseFloat($('#txtCurrentSalary').val()) || null,
                        ExpectedSalary: parseFloat($('#txtExpectedSalary').val()) || null,
                        Skills: $('#txtSkills').val(),
                        Education: $('#txtEducation').val(),
                        ResumeFileName: _uploadedFileName  // real filename from server
                    };

                    $.ajax({
                        url: '../../Handlers/CandidateHandler.ashx?action=save',
                        type: 'POST', contentType: 'application/json', dataType: 'json',
                        data: JSON.stringify(payload),
                        beforeSend: function () { $('#btnSave').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Saving...'); },
                        success: function (res) {
                            $('#btnSave').prop('disabled', false).html('<i class="fas fa-save me-2"></i>Save Candidate');
                            if (res.success) {
                                showToast('Candidate saved successfully!', 'success');
                                setTimeout(function () { window.location.href = 'CandidateList.aspx'; }, 1200);
                            } else { showToast(res.message || 'Error saving.', 'error'); }
                        },
                        error: function () {
                            $('#btnSave').prop('disabled', false).html('<i class="fas fa-save me-2"></i>Save Candidate');
                            showToast('Server error. Please try again.', 'error');
                        }
                    });
                });
            });

            // ── Real file upload function ────────────────────────────────────────
            function uploadResume(file) {
                // Client-side validation
                var ext = file.name.split('.').pop().toLowerCase();
                if ($.inArray(ext, ['pdf', 'doc', 'docx']) === -1) {
                    showToast('Only PDF, DOC, DOCX files are allowed.', 'warning');
                    return;
                }
                if (file.size > 5 * 1024 * 1024) {
                    showToast('File must be under 5 MB.', 'warning');
                    return;
                }

                // Show upload progress UI
                $('#resumeDropZone').addClass('uploading').html(
                    '<i class="fas fa-file-' + (ext === 'pdf' ? 'pdf text-danger' : 'word text-primary') + ' fa-2x"></i>' +
                    '<div class="upload-text mt-1">' + file.name + '</div>'
                );
                $('#ocrProgress').show();
                $('#ocrResult').hide();
                _uploadedFileName = null;

                // Build FormData
                var fd = new FormData();
                fd.append('resume', file, file.name);

                $.ajax({
                    url: '../../Handlers/CandidateHandler.ashx?action=uploadresume',
                    type: 'POST',
                    data: fd,
                    processData: false,
                    contentType: false,
                    dataType: 'json',
                    xhr: function () {
                        var xhr = new window.XMLHttpRequest();
                        xhr.upload.addEventListener('progress', function (e) {
                            if (e.lengthComputable) {
                                var pct = Math.round((e.loaded / e.total) * 100);
                                $('#ocrProgress .progress-bar').css('width', pct + '%').attr('aria-valuenow', pct);
                            }
                        }, false);
                        return xhr;
                    },
                    success: function (res) {
                        if (res.success) {
                            _uploadedFileName = res.fileName;

                            // Keep progress bar to simulate OCR Parsing
                            $('#ocrProgress span').text('Parsing resume with AI OCR...');

                            setTimeout(function () {
                                $('#ocrProgress').hide();
                                $('#ocrResult').html(
                                    '<span class="badge bg-success"><i class="fas fa-check me-1"></i>Resume uploaded & parsed: ' + file.name + '</span>'
                                ).show();
                                showToast('Resume uploaded and OCR parsed successfully!', 'success');

                                // OCR demo: auto-fill form fields
                                var sampleData = [
                                    { name: 'Rahul Mehta', email: 'rahul.mehta@email.com', phone: '9876543210', skills: 'C#, ASP.NET, SQL Server, JavaScript, jQuery, Bootstrap', exp: 4.5, company: 'TechSoft Pvt Ltd', salary: 600000, expected: 900000, edu: 'B.E. Computer Science, Mumbai University (2019)' },
                                    { name: 'Priya Nair', email: 'priya.nair@email.com', phone: '9123456780', skills: 'Java, Spring Boot, Microservices, AWS, Docker', exp: 3, company: 'InfoSys Ltd', salary: 700000, expected: 1000000, edu: 'MCA, Pune University (2020)' },
                                    { name: 'Ankit Sharma', email: 'ankit.s@email.com', phone: '9988776655', skills: 'React.js, Node.js, MongoDB, Express, TypeScript', exp: 2, company: 'StartupXYZ', salary: 500000, expected: 750000, edu: 'B.Tech IT, VIT (2022)' }
                                ];
                                var demo = sampleData[Math.floor(Math.random() * sampleData.length)];
                                $('#txtFullName').val(demo.name);
                                $('#txtEmail').val(demo.email);
                                $('#txtPhone').val(demo.phone);
                                $('#txtSkills').val(demo.skills);
                                $('#txtExperience').val(demo.exp);
                                $('#txtCurrentCompany').val(demo.company);
                                $('#txtCurrentSalary').val(demo.salary);
                                $('#txtExpectedSalary').val(demo.expected);
                                $('#txtEducation').val(demo.edu);
                            }, 1500); // Simulate processing time

                        } else {
                            $('#ocrProgress').hide();
                            resetDropZone();
                            showToast(res.message || 'Upload failed.', 'error');
                        }
                    },
                    error: function (xhr) {
                        $('#ocrProgress').hide();
                        resetDropZone();
                        showToast('Upload error: ' + (xhr.statusText || 'Unknown error'), 'error');
                    }
                });
            }

            function resetDropZone() {
                $('#resumeDropZone').removeClass('uploading').html(
                    '<i class="fas fa-cloud-upload-alt"></i>' +
                    '<div class="upload-text">Drag &amp; drop resume here or <span class="upload-browse">browse</span></div>' +
                    '<div class="upload-text mt-1"><small>Supports PDF, DOCX (max 5MB)</small></div>' +
                    '<input type="file" id="fileResume" accept=".pdf,.doc,.docx" style="display:none" />'
                );
                // Re-bind file input since it was replaced
                $('#fileResume').on('change', function () {
                    if (this.files[0]) uploadResume(this.files[0]);
                });
                _uploadedFileName = null;
            }
        </script>
    </asp:Content>
