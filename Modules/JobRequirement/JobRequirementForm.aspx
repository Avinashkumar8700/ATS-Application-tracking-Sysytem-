<%@ Page Title="Job Requirement Form" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="JobRequirementForm.aspx.cs" Inherits="Modules_JobRequirement_JobRequirementForm" %>

    <asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
        <i class="fas fa-briefcase me-2 text-primary"></i>Job Requirement Form
    </asp:Content>

    <asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
        <div class="page-header">
            <div>
                <h2 id="pageHeading">New Job Requirement</h2>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<%=ResolveUrl("~/Dashboard.aspx")%>">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="JobRequirementList.aspx">Job Requirements</a></li>
                        <li class="breadcrumb-item active">Form</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-8">
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-file-alt text-primary"></i>Requirement Details</h6>
                    </div>
                    <div class="card-body">
                        <input type="hidden" id="hfJobReqID" value="0" />
                        <div class="row g-3">
                            <div class="col-md-8">
                                <label class="form-label">Job Title <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="txtJobTitle"
                                    placeholder="e.g. Senior .NET Developer" required />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Department <span class="text-danger">*</span></label>
                                <select class="form-select" id="ddlDepartment" required>
                                    <option value="">Select Department</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Number of Positions <span class="text-danger">*</span></label>
                                <input type="number" class="form-control" id="txtNumPositions" min="1" value="1"
                                    required />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Min Experience (years) <span
                                        class="text-danger">*</span></label>
                                <input type="number" class="form-control" id="txtMinExperience" min="0" value="0"
                                    required />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Employment Type</label>
                                <select class="form-select" id="ddlEmpType">
                                    <option>Full-Time</option>
                                    <option>Part-Time</option>
                                    <option>Contract</option>
                                    <option>Internship</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Salary Range – Minimum (₹)</label>
                                <input type="number" class="form-control" id="txtSalaryMin" placeholder="e.g. 500000" />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Salary Range – Maximum (₹)</label>
                                <input type="number" class="form-control" id="txtSalaryMax"
                                    placeholder="e.g. 1200000" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">Job Description <span class="text-danger">*</span></label>
                                <textarea class="form-control" id="txtJobDesc" rows="6"
                                    placeholder="Describe the role, responsibilities, and required qualifications..."
                                    required></textarea>
                            </div>
                        </div>
                        <div class="mt-4 d-flex gap-2">
                            <button class="btn btn-primary" id="btnSave">
                                <i class="fas fa-save me-2"></i>Submit Requirement
                            </button>
                            <a class="btn btn-outline-secondary" href="JobRequirementList.aspx">
                                <i class="fas fa-arrow-left me-2"></i>Cancel
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="ats-card">
                    <div class="card-header">
                        <h6 class="card-title"><i class="fas fa-info-circle text-primary"></i>Submission Info</h6>
                    </div>
                    <div class="card-body">
                        <div class="mb-3 pb-3 border-bottom">
                            <div class="text-muted" style="font-size:.78rem">Submitted By</div>
                            <div class="fw-600">
                                <%=ATS.App_Code.SessionHelper.FullName%>
                            </div>
                        </div>
                        <div class="mb-3 pb-3 border-bottom">
                            <div class="text-muted" style="font-size:.78rem">Department</div>
                            <div class="fw-600">
                                <%=ATS.App_Code.SessionHelper.DepartmentName%>
                            </div>
                        </div>
                        <div class="mb-3">
                            <div class="text-muted" style="font-size:.78rem">Status after submission</div>
                            <span class="badge bg-warning">Pending Approval</span>
                        </div>
                        <div class="alert alert-info p-2" style="font-size:.8rem;">
                            <i class="fas fa-lightbulb me-1"></i>
                            The requirement will be reviewed by the HR Manager before allocation.
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:Content>

    <asp:Content ID="ScriptContent" ContentPlaceHolderID="ScriptContent" runat="server">
        <script>
            $(document).ready(function () {
                // Load departments
                $.get('../../Handlers/JobRequirementHandler.ashx?action=departments', function (data) {
                    data.departments.forEach(function (d) {
                        $('#ddlDepartment').append('<option value="' + d.DepartmentID + '">' + d.DepartmentName + '</option>');
                    });
                }, 'json');

                // Check edit mode
                var id = getQueryParam('id');
                if (id) {
                    $('#hfJobReqID').val(id);
                    $('#pageHeading').text('Edit Job Requirement');
                    $.get('../../Handlers/JobRequirementHandler.ashx?action=get&id=' + id, function (data) {
                        if (data.success) {
                            var r = data.requirement;
                            $('#txtJobTitle').val(r.JobTitle);
                            $('#ddlDepartment').val(r.DepartmentID);
                            $('#txtNumPositions').val(r.NumPositions);
                            $('#txtMinExperience').val(r.MinExperience);
                            $('#txtSalaryMin').val(r.SalaryRangeMin);
                            $('#txtSalaryMax').val(r.SalaryRangeMax);
                            $('#txtJobDesc').val(r.JobDescription);
                        }
                    }, 'json');
                }

                // Save
                $('#btnSave').on('click', function () {
                    if (!validateForm('')) {
                        var required = ['txtJobTitle', 'ddlDepartment', 'txtNumPositions', 'txtMinExperience', 'txtJobDesc'];
                        var valid = true;
                        required.forEach(function (id) {
                            var el = $('#' + id);
                            if (!el.val().trim()) { el.addClass('is-invalid'); valid = false; }
                            else el.removeClass('is-invalid');
                        });
                        if (!valid) { showToast('Please fill all required fields.', 'warning'); return; }
                    }

                    var payload = {
                        JobReqID: $('#hfJobReqID').val(),
                        JobTitle: $('#txtJobTitle').val(),
                        DepartmentID: $('#ddlDepartment').val(),
                        NumPositions: $('#txtNumPositions').val(),
                        MinExperience: $('#txtMinExperience').val(),
                        SalaryRangeMin: $('#txtSalaryMin').val() || 0,
                        SalaryRangeMax: $('#txtSalaryMax').val() || 0,
                        JobDescription: $('#txtJobDesc').val()
                    };

                    $.ajax({
                        url: '../../Handlers/JobRequirementHandler.ashx?action=save',
                        type: 'POST',
                        contentType: 'application/json',
                        dataType: 'json',
                        data: JSON.stringify(payload),
                        beforeSend: function () { $('#btnSave').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Saving...'); },
                        success: function (res) {
                            $('#btnSave').prop('disabled', false).html('<i class="fas fa-save me-2"></i>Submit Requirement');
                            if (res.success) {
                                showToast('Job requirement submitted successfully!', 'success');
                                setTimeout(function () { window.location.href = 'JobRequirementList.aspx'; }, 1200);
                            } else {
                                showToast(res.message || 'Error saving.', 'error');
                            }
                        }
                    });
                });
            });

            function getQueryParam(name) {
                var url = window.location.search;
                var params = new URLSearchParams(url);
                return params.get(name);
            }
        </script>
    </asp:Content>
