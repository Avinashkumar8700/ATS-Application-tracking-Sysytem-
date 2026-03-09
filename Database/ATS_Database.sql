-- ============================================
-- ATS (Application Tracking System) Database
-- SQL Server Script
-- ============================================
USE master;
GO
IF EXISTS (
        SELECT name
        FROM sys.databases
        WHERE name = N'ATS_DB'
    ) DROP DATABASE ATS_DB;
GO
CREATE DATABASE ATS_DB;
GO
USE ATS_DB;
GO
-- ============================================
    -- TABLE: Roles
    -- ============================================
    CREATE TABLE Roles (
        RoleID INT IDENTITY(1, 1) PRIMARY KEY,
        RoleName NVARCHAR(50) NOT NULL UNIQUE,
        Description NVARCHAR(200),
        IsActive BIT NOT NULL DEFAULT 1,
        CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
    );
-- ============================================
-- TABLE: Departments
-- ============================================
CREATE TABLE Departments (
    DepartmentID INT IDENTITY(1, 1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
    DepartmentCode NVARCHAR(20) NOT NULL,
    HeadOfDept NVARCHAR(100),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- TABLE: Users
-- ============================================
CREATE TABLE Users (
    UserID INT IDENTITY(1, 1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Username NVARCHAR(50) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(256) NOT NULL,
    RoleID INT NOT NULL REFERENCES Roles(RoleID),
    DepartmentID INT REFERENCES Departments(DepartmentID),
    Phone NVARCHAR(20),
    IsActive BIT NOT NULL DEFAULT 1,
    LastLogin DATETIME,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- TABLE: JobRequirements
-- ============================================
CREATE TABLE JobRequirements (
    JobReqID INT IDENTITY(1, 1) PRIMARY KEY,
    JobTitle NVARCHAR(150) NOT NULL,
    DepartmentID INT NOT NULL REFERENCES Departments(DepartmentID),
    NumPositions INT NOT NULL,
    MinExperience INT NOT NULL DEFAULT 0,
    -- in years
    SalaryRangeMin DECIMAL(12, 2),
    SalaryRangeMax DECIMAL(12, 2),
    JobDescription NVARCHAR(MAX),
    RequestedByID INT NOT NULL REFERENCES Users(UserID),
    RequestDate DATETIME NOT NULL DEFAULT GETDATE(),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    -- Pending, Approved, Rejected
    ApprovedByID INT REFERENCES Users(UserID),
    ApprovalDate DATETIME,
    ApprovalRemarks NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- TABLE: RequirementAllocations
-- ============================================
CREATE TABLE RequirementAllocations (
    AllocationID INT IDENTITY(1, 1) PRIMARY KEY,
    JobReqID INT NOT NULL REFERENCES JobRequirements(JobReqID),
    RecruiterID INT NOT NULL REFERENCES Users(UserID),
    AllocatedByID INT NOT NULL REFERENCES Users(UserID),
    NumPositions INT NOT NULL,
    Priority NVARCHAR(20) NOT NULL DEFAULT 'Medium',
    -- Low, Medium, High, Critical
    DueDate DATE NOT NULL,
    Notes NVARCHAR(500),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Active',
    -- Active, Completed, Closed
    AllocationDate DATETIME NOT NULL DEFAULT GETDATE(),
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: CandidateSources
-- ============================================
CREATE TABLE CandidateSources (
    SourceID INT IDENTITY(1, 1) PRIMARY KEY,
    SourceName NVARCHAR(100) NOT NULL UNIQUE,
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: Candidates
-- ============================================
CREATE TABLE Candidates (
    CandidateID INT IDENTITY(1, 1) PRIMARY KEY,
    JobReqID INT NOT NULL REFERENCES JobRequirements(JobReqID),
    AllocationID INT REFERENCES RequirementAllocations(AllocationID),
    AddedByID INT NOT NULL REFERENCES Users(UserID),
    SourceID INT REFERENCES CandidateSources(SourceID),
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL,
    Phone NVARCHAR(20),
    Skills NVARCHAR(MAX),
    ExperienceYears DECIMAL(4, 1),
    CurrentCompany NVARCHAR(150),
    CurrentSalary DECIMAL(12, 2),
    ExpectedSalary DECIMAL(12, 2),
    Education NVARCHAR(MAX),
    ResumeFileName NVARCHAR(300),
    ResumeFilePath NVARCHAR(500),
    LinkedInURL NVARCHAR(300),
    Status NVARCHAR(50) NOT NULL DEFAULT 'Active',
    -- Active, Screening, Interview, Selected, Rejected, Offered, Hired
    Stage NVARCHAR(50) NOT NULL DEFAULT 'Sourced',
    -- Sourced, Screened, Interview, PreOffer, DocumentUpload, OfferSent, Hired
    AddedDate DATETIME NOT NULL DEFAULT GETDATE(),
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: CandidateSkills
-- ============================================
CREATE TABLE CandidateSkills (
    SkillID INT IDENTITY(1, 1) PRIMARY KEY,
    CandidateID INT NOT NULL REFERENCES Candidates(CandidateID),
    SkillName NVARCHAR(100) NOT NULL,
    SkillLevel NVARCHAR(20) -- Beginner, Intermediate, Expert
);
-- ============================================
-- TABLE: InterviewRoundTypes  (master)
-- ============================================
CREATE TABLE InterviewRoundTypes (
    RoundTypeID INT IDENTITY(1, 1) PRIMARY KEY,
    RoundName NVARCHAR(100) NOT NULL,
    RoundOrder INT NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: Interviews (scheduled sessions)
-- ============================================
CREATE TABLE Interviews (
    InterviewID INT IDENTITY(1, 1) PRIMARY KEY,
    CandidateID INT NOT NULL REFERENCES Candidates(CandidateID),
    RoundTypeID INT NOT NULL REFERENCES InterviewRoundTypes(RoundTypeID),
    InterviewerID INT NOT NULL REFERENCES Users(UserID),
    ScheduledByID INT NOT NULL REFERENCES Users(UserID),
    InterviewDate DATETIME NOT NULL,
    InterviewMode NVARCHAR(30) DEFAULT 'In-Person',
    -- In-Person, Online, Phone
    MeetingLink NVARCHAR(300),
    Venue NVARCHAR(200),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    -- Scheduled, Completed, Cancelled, Rescheduled
    Result NVARCHAR(20),
    -- Pass, Fail, Hold
    Feedback NVARCHAR(MAX),
    Rating INT,
    -- 1-5
    ScheduledDate DATETIME NOT NULL DEFAULT GETDATE(),
    CompletedDate DATETIME,
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: InterviewFeedback
-- ============================================
CREATE TABLE InterviewFeedback (
    FeedbackID INT IDENTITY(1, 1) PRIMARY KEY,
    InterviewID INT NOT NULL REFERENCES Interviews(InterviewID),
    InterviewerID INT NOT NULL REFERENCES Users(UserID),
    TechnicalScore INT,
    -- out of 10
    CommunicationScore INT,
    AttitudeScore INT,
    OverallScore INT,
    Strengths NVARCHAR(500),
    Weaknesses NVARCHAR(500),
    Recommendation NVARCHAR(20),
    -- Hire, Reject, Hold
    Comments NVARCHAR(MAX),
    FeedbackDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- TABLE: PreOffers
-- ============================================
CREATE TABLE PreOffers (
    PreOfferID INT IDENTITY(1, 1) PRIMARY KEY,
    CandidateID INT NOT NULL REFERENCES Candidates(CandidateID) UNIQUE,
    JobReqID INT NOT NULL REFERENCES JobRequirements(JobReqID),
    PreparedByID INT NOT NULL REFERENCES Users(UserID),
    FinalSalary DECIMAL(12, 2) NOT NULL,
    JoiningDate DATE NOT NULL,
    ReportingMgrID INT REFERENCES Users(UserID),
    ReportingMgr NVARCHAR(100),
    JobTitle NVARCHAR(150),
    Department NVARCHAR(100),
    WorkLocation NVARCHAR(200),
    AdditionalBenefits NVARCHAR(MAX),
    CandidateStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    -- Pending, Accepted, Rejected
    PreparedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CandidateResponseDate DATETIME,
    Notes NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: DocumentTypes (master)
-- ============================================
CREATE TABLE DocumentTypes (
    DocTypeID INT IDENTITY(1, 1) PRIMARY KEY,
    DocTypeName NVARCHAR(100) NOT NULL,
    IsMandatory BIT NOT NULL DEFAULT 1,
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: CandidateDocuments
-- ============================================
CREATE TABLE CandidateDocuments (
    DocumentID INT IDENTITY(1, 1) PRIMARY KEY,
    CandidateID INT NOT NULL REFERENCES Candidates(CandidateID),
    DocTypeID INT NOT NULL REFERENCES DocumentTypes(DocTypeID),
    FileName NVARCHAR(300) NOT NULL,
    FilePath NVARCHAR(500) NOT NULL,
    FileSize BIGINT,
    UploadedDate DATETIME NOT NULL DEFAULT GETDATE(),
    VerificationStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    -- Pending, Verified, Rejected
    VerifiedByID INT REFERENCES Users(UserID),
    VerificationDate DATETIME,
    VerificationRemarks NVARCHAR(300),
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: OfferLetters
-- ============================================
CREATE TABLE OfferLetters (
    OfferLetterID INT IDENTITY(1, 1) PRIMARY KEY,
    CandidateID INT NOT NULL REFERENCES Candidates(CandidateID) UNIQUE,
    PreOfferID INT REFERENCES PreOffers(PreOfferID),
    GeneratedByID INT NOT NULL REFERENCES Users(UserID),
    OfferLetterNo NVARCHAR(50) NOT NULL UNIQUE,
    OfferDate DATE NOT NULL DEFAULT GETDATE(),
    ExpiryDate DATE,
    FinalSalary DECIMAL(12, 2) NOT NULL,
    JoiningDate DATE NOT NULL,
    JobTitle NVARCHAR(150) NOT NULL,
    DepartmentID INT REFERENCES Departments(DepartmentID),
    ReportingMgr NVARCHAR(100),
    WorkLocation NVARCHAR(200),
    OfferLetterContent NVARCHAR(MAX),
    OfferStatus NVARCHAR(20) NOT NULL DEFAULT 'Draft',
    -- Draft, Sent, Accepted, Rejected, Expired
    EmailSentDate DATETIME,
    CandidateResponse NVARCHAR(20),
    ResponseDate DATETIME,
    GeneratedDate DATETIME NOT NULL DEFAULT GETDATE(),
    IsActive BIT NOT NULL DEFAULT 1
);
-- ============================================
-- TABLE: ActivityLog (audit trail)
-- ============================================
CREATE TABLE ActivityLog (
    LogID INT IDENTITY(1, 1) PRIMARY KEY,
    UserID INT REFERENCES Users(UserID),
    Module NVARCHAR(50),
    Action NVARCHAR(100),
    EntityType NVARCHAR(50),
    EntityID INT,
    Description NVARCHAR(500),
    IPAddress NVARCHAR(50),
    LogDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- TABLE: Notifications
-- ============================================
CREATE TABLE Notifications (
    NotificationID INT IDENTITY(1, 1) PRIMARY KEY,
    UserID INT NOT NULL REFERENCES Users(UserID),
    Title NVARCHAR(200) NOT NULL,
    Message NVARCHAR(MAX),
    Type NVARCHAR(30) DEFAULT 'Info',
    -- Info, Warning, Success, Error
    IsRead BIT NOT NULL DEFAULT 0,
    RelatedModule NVARCHAR(50),
    RelatedID INT,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);
-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX IX_Users_RoleID ON Users(RoleID);
CREATE INDEX IX_Users_DepartmentID ON Users(DepartmentID);
CREATE INDEX IX_JobReq_DeptID ON JobRequirements(DepartmentID);
CREATE INDEX IX_JobReq_Status ON JobRequirements(Status);
CREATE INDEX IX_Candidates_JobReqID ON Candidates(JobReqID);
CREATE INDEX IX_Candidates_Status ON Candidates(Status);
CREATE INDEX IX_Interviews_CandidateID ON Interviews(CandidateID);
CREATE INDEX IX_Interviews_Status ON Interviews(Status);
CREATE INDEX IX_OfferLetters_Status ON OfferLetters(OfferStatus);
-- ============================================
-- SEED DATA: Roles
-- ============================================
INSERT INTO Roles (RoleName, Description)
VALUES ('Admin', 'System Administrator'),
    (
        'HR Manager',
        'Approves job requirements, monitors recruitment'
    ),
    (
        'HR Recruiter',
        'Sources candidates, schedules interviews'
    ),
    (
        'Interviewer',
        'Conducts interviews, provides feedback'
    ),
    (
        'Department Head',
        'Submits job requirement requests'
    );
-- ============================================
-- SEED DATA: Departments
-- ============================================
INSERT INTO Departments (DepartmentName, DepartmentCode, HeadOfDept)
VALUES ('Human Resources', 'HR', 'HR Director'),
    ('Information Technology', 'IT', 'CTO'),
    ('Finance', 'FIN', 'CFO'),
    ('Marketing', 'MKT', 'CMO'),
    ('Operations', 'OPS', 'COO'),
    ('Sales', 'SLS', 'VP Sales'),
    ('Product', 'PRD', 'CPO'),
    ('Design', 'DSN', 'Design Lead'),
    ('Legal', 'LGL', 'Legal Head'),
    ('Administration', 'ADM', 'Admin Head');
-- ============================================
-- SEED DATA: CandidateSources
-- ============================================
INSERT INTO CandidateSources (SourceName)
VALUES ('Job Portal - Naukri'),
    ('Job Portal - LinkedIn'),
    ('Job Portal - Indeed'),
    ('Company Career Page'),
    ('Employee Referral'),
    ('Campus Placement'),
    ('Recruitment Agency'),
    ('Walk-In'),
    ('Social Media'),
    ('Manual Entry');
-- ============================================
-- SEED DATA: InterviewRoundTypes
-- ============================================
INSERT INTO InterviewRoundTypes (RoundName, RoundOrder)
VALUES ('HR Round', 1),
    ('Skills Test', 2),
    ('Manager Round', 3),
    ('HR Negotiation', 4),
    ('Technical Round', 5),
    ('Final Round', 6);
-- ============================================
-- SEED DATA: DocumentTypes
-- ============================================
INSERT INTO DocumentTypes (DocTypeName, IsMandatory)
VALUES ('Aadhaar Card', 1),
    ('PAN Card', 1),
    ('Education Certificates', 1),
    ('Experience Letters', 0),
    ('Photograph', 1),
    ('Bank Details', 1),
    ('Previous Salary Slip', 0),
    ('Offer Letter Acceptance', 1);
-- ============================================
-- SEED DATA: Admin User (Password: Admin@123)
-- SHA-256 hash stored for Admin@123
-- ============================================
INSERT INTO Users (
        FullName,
        Email,
        Username,
        PasswordHash,
        RoleID,
        DepartmentID
    )
VALUES (
        'System Administrator',
        'admin@ats.com',
        'admin',
        '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        -- SHA256 of Admin@123
        1,
        -- Admin
        1 -- HR Department
    );
INSERT INTO Users (
        FullName,
        Email,
        Username,
        PasswordHash,
        RoleID,
        DepartmentID
    )
VALUES (
        'Sarah Johnson',
        'hrmanager@ats.com',
        'hrmanager',
        '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        2,
        -- HR Manager
        1
    );
INSERT INTO Users (
        FullName,
        Email,
        Username,
        PasswordHash,
        RoleID,
        DepartmentID
    )
VALUES (
        'Mike Chen',
        'recruiter1@ats.com',
        'recruiter1',
        '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        3,
        -- HR Recruiter
        1
    );
INSERT INTO Users (
        FullName,
        Email,
        Username,
        PasswordHash,
        RoleID,
        DepartmentID
    )
VALUES (
        'Priya Sharma',
        'interviewer1@ats.com',
        'interviewer1',
        '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        4,
        -- Interviewer
        2 -- IT Dept
    );
INSERT INTO Users (
        FullName,
        Email,
        Username,
        PasswordHash,
        RoleID,
        DepartmentID
    )
VALUES (
        'Rajesh Kumar',
        'depthead@ats.com',
        'depthead',
        '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        5,
        -- Department Head
        2 -- IT Dept
    );
-- ============================================
-- STORED PROCEDURES
-- ============================================
-- sp_Login
GO
CREATE PROCEDURE sp_Login @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(256) AS BEGIN
SET NOCOUNT ON;
SELECT u.UserID,
    u.FullName,
    u.Email,
    u.Username,
    u.RoleID,
    r.RoleName,
    u.DepartmentID,
    d.DepartmentName
FROM Users u
    INNER JOIN Roles r ON u.RoleID = r.RoleID
    LEFT JOIN Departments d ON u.DepartmentID = d.DepartmentID
WHERE u.Username = @Username
    AND u.PasswordHash = @PasswordHash
    AND u.IsActive = 1;
UPDATE Users
SET LastLogin = GETDATE()
WHERE Username = @Username;
END
GO
-- sp_GetAllJobRequirements
    CREATE PROCEDURE sp_GetAllJobRequirements @Status NVARCHAR(20) = NULL,
    @DepartmentID INT = NULL AS BEGIN
SET NOCOUNT ON;
SELECT jr.JobReqID,
    jr.JobTitle,
    d.DepartmentName,
    jr.NumPositions,
    jr.MinExperience,
    jr.SalaryRangeMin,
    jr.SalaryRangeMax,
    jr.JobDescription,
    jr.RequestDate,
    jr.Status,
    u.FullName AS RequestedBy,
    appUser.FullName AS ApprovedBy,
    jr.ApprovalDate,
    jr.ApprovalRemarks,
    (
        SELECT COUNT(*)
        FROM Candidates c
        WHERE c.JobReqID = jr.JobReqID
            AND c.IsActive = 1
    ) AS CandidateCount
FROM JobRequirements jr
    INNER JOIN Departments d ON jr.DepartmentID = d.DepartmentID
    INNER JOIN Users u ON jr.RequestedByID = u.UserID
    LEFT JOIN Users appUser ON jr.ApprovedByID = appUser.UserID
WHERE jr.IsActive = 1
    AND (
        @Status IS NULL
        OR jr.Status = @Status
    )
    AND (
        @DepartmentID IS NULL
        OR jr.DepartmentID = @DepartmentID
    )
ORDER BY jr.RequestDate DESC;
END
GO
-- sp_SaveJobRequirement
    CREATE PROCEDURE sp_SaveJobRequirement @JobReqID INT = 0,
    @JobTitle NVARCHAR(150),
    @DepartmentID INT,
    @NumPositions INT,
    @MinExperience INT,
    @SalaryRangeMin DECIMAL(12, 2),
    @SalaryRangeMax DECIMAL(12, 2),
    @JobDescription NVARCHAR(MAX),
    @RequestedByID INT AS BEGIN
SET NOCOUNT ON;
IF @JobReqID = 0 BEGIN
INSERT INTO JobRequirements (
        JobTitle,
        DepartmentID,
        NumPositions,
        MinExperience,
        SalaryRangeMin,
        SalaryRangeMax,
        JobDescription,
        RequestedByID
    )
VALUES (
        @JobTitle,
        @DepartmentID,
        @NumPositions,
        @MinExperience,
        @SalaryRangeMin,
        @SalaryRangeMax,
        @JobDescription,
        @RequestedByID
    );
SELECT SCOPE_IDENTITY() AS NewID;
END
ELSE BEGIN
UPDATE JobRequirements
SET JobTitle = @JobTitle,
    DepartmentID = @DepartmentID,
    NumPositions = @NumPositions,
    MinExperience = @MinExperience,
    SalaryRangeMin = @SalaryRangeMin,
    SalaryRangeMax = @SalaryRangeMax,
    JobDescription = @JobDescription
WHERE JobReqID = @JobReqID;
SELECT @JobReqID AS NewID;
END
END
GO
-- sp_ApproveRejectJobRequirement
    CREATE PROCEDURE sp_ApproveRejectJobRequirement @JobReqID INT,
    @Status NVARCHAR(20),
    @ApprovedByID INT,
    @Remarks NVARCHAR(500) AS BEGIN
SET NOCOUNT ON;
UPDATE JobRequirements
SET Status = @Status,
    ApprovedByID = @ApprovedByID,
    ApprovalDate = GETDATE(),
    ApprovalRemarks = @Remarks
WHERE JobReqID = @JobReqID;
END
GO
-- sp_GetApprovedRequirementsForAllocation
    CREATE PROCEDURE sp_GetApprovedRequirementsForAllocation AS BEGIN
SET NOCOUNT ON;
SELECT jr.JobReqID,
    jr.JobTitle,
    d.DepartmentName,
    jr.NumPositions,
    jr.RequestDate,
    ra.AllocationID,
    ra.RecruiterID,
    u2.FullName AS RecruiterName,
    ra.Priority,
    ra.DueDate,
    ra.Status AS AllocStatus,
    (
        SELECT COUNT(*)
        FROM Candidates c
        WHERE c.JobReqID = jr.JobReqID
    ) AS CandidateCount
FROM JobRequirements jr
    INNER JOIN Departments d ON jr.DepartmentID = d.DepartmentID
    LEFT JOIN RequirementAllocations ra ON jr.JobReqID = ra.JobReqID
    AND ra.IsActive = 1
    LEFT JOIN Users u2 ON ra.RecruiterID = u2.UserID
WHERE jr.Status = 'Approved'
    AND jr.IsActive = 1
ORDER BY jr.RequestDate DESC;
END
GO
-- sp_SaveAllocation
    CREATE PROCEDURE sp_SaveAllocation @AllocationID INT = 0,
    @JobReqID INT,
    @RecruiterID INT,
    @AllocatedByID INT,
    @NumPositions INT,
    @Priority NVARCHAR(20),
    @DueDate DATE,
    @Notes NVARCHAR(500) AS BEGIN
SET NOCOUNT ON;
IF @AllocationID = 0 BEGIN
INSERT INTO RequirementAllocations (
        JobReqID,
        RecruiterID,
        AllocatedByID,
        NumPositions,
        Priority,
        DueDate,
        Notes
    )
VALUES (
        @JobReqID,
        @RecruiterID,
        @AllocatedByID,
        @NumPositions,
        @Priority,
        @DueDate,
        @Notes
    );
SELECT SCOPE_IDENTITY() AS NewID;
END
ELSE BEGIN
UPDATE RequirementAllocations
SET RecruiterID = @RecruiterID,
    NumPositions = @NumPositions,
    Priority = @Priority,
    DueDate = @DueDate,
    Notes = @Notes
WHERE AllocationID = @AllocationID;
SELECT @AllocationID AS NewID;
END
END
GO
-- sp_GetCandidates
    CREATE PROCEDURE sp_GetCandidates @JobReqID INT = NULL,
    @Status NVARCHAR(50) = NULL,
    @RecruiterID INT = NULL AS BEGIN
SET NOCOUNT ON;
SELECT c.CandidateID,
    c.FullName,
    c.Email,
    c.Phone,
    c.Skills,
    c.ExperienceYears,
    c.CurrentCompany,
    c.ExpectedSalary,
    c.Status,
    c.Stage,
    c.AddedDate,
    c.ResumeFileName,
    jr.JobTitle,
    d.DepartmentName,
    cs.SourceName,
    u.FullName AS AddedBy
FROM Candidates c
    INNER JOIN JobRequirements jr ON c.JobReqID = jr.JobReqID
    INNER JOIN Departments d ON jr.DepartmentID = d.DepartmentID
    LEFT JOIN CandidateSources cs ON c.SourceID = cs.SourceID
    LEFT JOIN Users u ON c.AddedByID = u.UserID
    LEFT JOIN RequirementAllocations ra ON c.AllocationID = ra.AllocationID
WHERE c.IsActive = 1
    AND (
        @JobReqID IS NULL
        OR c.JobReqID = @JobReqID
    )
    AND (
        @Status IS NULL
        OR c.Status = @Status
    )
    AND (
        @RecruiterID IS NULL
        OR ra.RecruiterID = @RecruiterID
    )
ORDER BY c.AddedDate DESC;
END
GO
-- sp_SaveCandidate
    CREATE PROCEDURE sp_SaveCandidate @CandidateID INT = 0,
    @JobReqID INT,
    @AllocationID INT = NULL,
    @AddedByID INT,
    @SourceID INT = NULL,
    @FullName NVARCHAR(100),
    @Email NVARCHAR(150),
    @Phone NVARCHAR(20),
    @Skills NVARCHAR(MAX),
    @ExperienceYears DECIMAL(4, 1),
    @CurrentCompany NVARCHAR(150),
    @CurrentSalary DECIMAL(12, 2),
    @ExpectedSalary DECIMAL(12, 2),
    @Education NVARCHAR(MAX),
    @ResumeFileName NVARCHAR(300) = NULL,
    @ResumeFilePath NVARCHAR(500) = NULL AS BEGIN
SET NOCOUNT ON;
IF @CandidateID = 0 BEGIN
INSERT INTO Candidates (
        JobReqID,
        AllocationID,
        AddedByID,
        SourceID,
        FullName,
        Email,
        Phone,
        Skills,
        ExperienceYears,
        CurrentCompany,
        CurrentSalary,
        ExpectedSalary,
        Education,
        ResumeFileName,
        ResumeFilePath
    )
VALUES (
        @JobReqID,
        @AllocationID,
        @AddedByID,
        @SourceID,
        @FullName,
        @Email,
        @Phone,
        @Skills,
        @ExperienceYears,
        @CurrentCompany,
        @CurrentSalary,
        @ExpectedSalary,
        @Education,
        @ResumeFileName,
        @ResumeFilePath
    );
SELECT SCOPE_IDENTITY() AS NewID;
END
ELSE BEGIN
UPDATE Candidates
SET FullName = @FullName,
    Email = @Email,
    Phone = @Phone,
    Skills = @Skills,
    ExperienceYears = @ExperienceYears,
    CurrentCompany = @CurrentCompany,
    CurrentSalary = @CurrentSalary,
    ExpectedSalary = @ExpectedSalary,
    Education = @Education
WHERE CandidateID = @CandidateID;
SELECT @CandidateID AS NewID;
END
END
GO
-- sp_GetInterviews
    CREATE PROCEDURE sp_GetInterviews @CandidateID INT = NULL,
    @InterviewerID INT = NULL,
    @Status NVARCHAR(20) = NULL AS BEGIN
SET NOCOUNT ON;
SELECT i.InterviewID,
    c.FullName AS CandidateName,
    c.Email,
    c.Phone,
    jr.JobTitle,
    d.DepartmentName,
    irt.RoundName,
    irt.RoundOrder,
    u.FullName AS InterviewerName,
    i.InterviewDate,
    i.InterviewMode,
    i.MeetingLink,
    i.Venue,
    i.Status,
    i.Result,
    i.Feedback,
    i.Rating,
    i.ScheduledDate,
    i.CompletedDate
FROM Interviews i
    INNER JOIN Candidates c ON i.CandidateID = c.CandidateID
    INNER JOIN JobRequirements jr ON c.JobReqID = jr.JobReqID
    INNER JOIN Departments d ON jr.DepartmentID = d.DepartmentID
    INNER JOIN InterviewRoundTypes irt ON i.RoundTypeID = irt.RoundTypeID
    INNER JOIN Users u ON i.InterviewerID = u.UserID
WHERE i.IsActive = 1
    AND (
        @CandidateID IS NULL
        OR i.CandidateID = @CandidateID
    )
    AND (
        @InterviewerID IS NULL
        OR i.InterviewerID = @InterviewerID
    )
    AND (
        @Status IS NULL
        OR i.Status = @Status
    )
ORDER BY i.InterviewDate DESC;
END
GO
-- sp_SaveInterview
    CREATE PROCEDURE sp_SaveInterview @InterviewID INT = 0,
    @CandidateID INT,
    @RoundTypeID INT,
    @InterviewerID INT,
    @ScheduledByID INT,
    @InterviewDate DATETIME,
    @InterviewMode NVARCHAR(30),
    @MeetingLink NVARCHAR(300),
    @Venue NVARCHAR(200) AS BEGIN
SET NOCOUNT ON;
IF @InterviewID = 0 BEGIN
INSERT INTO Interviews (
        CandidateID,
        RoundTypeID,
        InterviewerID,
        ScheduledByID,
        InterviewDate,
        InterviewMode,
        MeetingLink,
        Venue
    )
VALUES (
        @CandidateID,
        @RoundTypeID,
        @InterviewerID,
        @ScheduledByID,
        @InterviewDate,
        @InterviewMode,
        @MeetingLink,
        @Venue
    );
SELECT SCOPE_IDENTITY() AS NewID;
END
ELSE BEGIN
UPDATE Interviews
SET RoundTypeID = @RoundTypeID,
    InterviewerID = @InterviewerID,
    InterviewDate = @InterviewDate,
    InterviewMode = @InterviewMode,
    MeetingLink = @MeetingLink,
    Venue = @Venue
WHERE InterviewID = @InterviewID;
SELECT @InterviewID AS NewID;
END
END
GO
-- sp_UpdateInterviewResult
    CREATE PROCEDURE sp_UpdateInterviewResult @InterviewID INT,
    @Result NVARCHAR(20),
    @Feedback NVARCHAR(MAX),
    @Rating INT,
    @UpdatedByID INT AS BEGIN
SET NOCOUNT ON;
UPDATE Interviews
SET Status = 'Completed',
    Result = @Result,
    Feedback = @Feedback,
    Rating = @Rating,
    CompletedDate = GETDATE()
WHERE InterviewID = @InterviewID;
-- If Pass and all rounds complete, update candidate stage
DECLARE @CandidateID INT;
SELECT @CandidateID = CandidateID
FROM Interviews
WHERE InterviewID = @InterviewID;
IF @Result = 'Fail'
UPDATE Candidates
SET Status = 'Rejected'
WHERE CandidateID = @CandidateID;
END
GO
-- sp_SavePreOffer
    CREATE PROCEDURE sp_SavePreOffer @PreOfferID INT = 0,
    @CandidateID INT,
    @JobReqID INT,
    @PreparedByID INT,
    @FinalSalary DECIMAL(12, 2),
    @JoiningDate DATE,
    @ReportingMgr NVARCHAR(100),
    @JobTitle NVARCHAR(150),
    @Department NVARCHAR(100),
    @WorkLocation NVARCHAR(200),
    @AdditionalBenefits NVARCHAR(MAX) AS BEGIN
SET NOCOUNT ON;
IF @PreOfferID = 0 BEGIN
INSERT INTO PreOffers (
        CandidateID,
        JobReqID,
        PreparedByID,
        FinalSalary,
        JoiningDate,
        ReportingMgr,
        JobTitle,
        Department,
        WorkLocation,
        AdditionalBenefits
    )
VALUES (
        @CandidateID,
        @JobReqID,
        @PreparedByID,
        @FinalSalary,
        @JoiningDate,
        @ReportingMgr,
        @JobTitle,
        @Department,
        @WorkLocation,
        @AdditionalBenefits
    );
-- Update candidate stage
UPDATE Candidates
SET Stage = 'PreOffer',
    Status = 'Selected'
WHERE CandidateID = @CandidateID;
SELECT SCOPE_IDENTITY() AS NewID;
END
ELSE BEGIN
UPDATE PreOffers
SET FinalSalary = @FinalSalary,
    JoiningDate = @JoiningDate,
    ReportingMgr = @ReportingMgr,
    WorkLocation = @WorkLocation,
    AdditionalBenefits = @AdditionalBenefits
WHERE PreOfferID = @PreOfferID;
SELECT @PreOfferID AS NewID;
END
END
GO
-- sp_GetDashboardStats
    CREATE PROCEDURE sp_GetDashboardStats @UserID INT,
    @RoleID INT AS BEGIN
SET NOCOUNT ON;
SELECT (
        SELECT COUNT(*)
        FROM JobRequirements
        WHERE Status = 'Approved'
            AND IsActive = 1
    ) AS OpenPositions,
    (
        SELECT COUNT(*)
        FROM JobRequirements
        WHERE Status = 'Pending'
            AND IsActive = 1
    ) AS PendingApprovals,
    (
        SELECT COUNT(*)
        FROM Candidates
        WHERE IsActive = 1
    ) AS TotalCandidates,
    (
        SELECT COUNT(*)
        FROM Candidates
        WHERE Status = 'Active'
            AND IsActive = 1
    ) AS ActiveCandidates,
    (
        SELECT COUNT(*)
        FROM Interviews
        WHERE CAST(InterviewDate AS DATE) = CAST(GETDATE() AS DATE)
            AND IsActive = 1
    ) AS InterviewsToday,
    (
        SELECT COUNT(*)
        FROM Interviews
        WHERE Status = 'Scheduled'
            AND IsActive = 1
    ) AS ScheduledInterviews,
    (
        SELECT COUNT(*)
        FROM OfferLetters
        WHERE OfferStatus = 'Sent'
            AND IsActive = 1
    ) AS OffersPending,
    (
        SELECT COUNT(*)
        FROM OfferLetters
        WHERE OfferStatus = 'Accepted'
            AND IsActive = 1
    ) AS OffersAccepted,
    (
        SELECT COUNT(*)
        FROM Candidates
        WHERE Status = 'Hired'
            AND IsActive = 1
    ) AS TotalHired;
END
GO
PRINT 'ATS Database created successfully!';
PRINT 'Default login credentials:';
PRINT '  Admin:         admin / Admin@123';
PRINT '  HR Manager:    hrmanager / Admin@123';
PRINT '  HR Recruiter:  recruiter1 / Admin@123';
PRINT '  Interviewer:   interviewer1 / Admin@123';
PRINT '  Dept Head:     depthead / Admin@123';
