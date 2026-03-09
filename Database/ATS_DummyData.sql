-- ============================================
-- ATS Dummy Data Script
-- Run AFTER ATS_Database.sql
-- ============================================

USE ATS_DB;
GO

-- ============================================
-- 1. JOB REQUIREMENTS (10 records, various statuses)
-- ============================================
INSERT INTO JobRequirements (JobTitle, DepartmentID, NumPositions, MinExperience, SalaryRangeMin, SalaryRangeMax, JobDescription, RequestedByID, Status, ApprovedByID, ApprovalDate, ApprovalRemarks)
VALUES
('Senior Software Engineer',   2, 3, 3, 800000,  1500000, 'Looking for a skilled .NET/Java developer with cloud experience.', 2, 'Approved', 2, DATEADD(day,-20,GETDATE()), 'Approved - urgent hiring'),
('UI/UX Designer',             8, 2, 2, 600000,   900000, 'Need a creative designer proficient in Figma, Adobe XD.', 2, 'Approved', 2, DATEADD(day,-18,GETDATE()), 'Approved'),
('Data Analyst',               3, 1, 2, 700000,  1000000, 'Experience in Power BI, Tableau, SQL required.', 2, 'Approved', 2, DATEADD(day,-15,GETDATE()), 'Approved - new team'),
('HR Business Partner',        1, 1, 4, 800000,  1200000, 'Manages HR operations and employee relations.', 2, 'Approved', 2, DATEADD(day,-12,GETDATE()), 'Approved'),
('Digital Marketing Manager',  4, 2, 3, 700000,  1100000, 'Lead digital campaigns, SEO/SEM, social media.', 5, 'Approved', 2, DATEADD(day,-10,GETDATE()), 'Approved'),
('DevOps Engineer',            2, 2, 3, 900000,  1600000, 'CI/CD, Docker, Kubernetes, AWS/Azure experience needed.', 5, 'Pending',  NULL, NULL, NULL),
('Sales Manager',              6, 3, 5, 900000,  1800000, 'Lead a regional sales team, achieve quarterly targets.', 5, 'Pending',  NULL, NULL, NULL),
('Product Manager',            7, 1, 4, 1200000, 2000000, 'Define product roadmap, work with engineering and design.', 5, 'Rejected', 2, DATEADD(day,-8,GETDATE()), 'Budget not approved yet'),
('Legal Counsel',              9, 1, 5, 1500000, 2500000, 'Handle corporate contracts and compliance.', 5, 'Pending',  NULL, NULL, NULL),
('Operations Supervisor',      5, 4, 2, 500000,   800000, 'Oversee day-to-day operations of the warehouse team.', 5, 'Approved', 2, DATEADD(day,-5,GETDATE()), 'Approved - batch hiring');

-- Get JobReqIDs for reference
DECLARE @jr1 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='Senior Software Engineer');
DECLARE @jr2 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='UI/UX Designer');
DECLARE @jr3 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='Data Analyst');
DECLARE @jr4 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='HR Business Partner');
DECLARE @jr5 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='Digital Marketing Manager');
DECLARE @jr10 INT = (SELECT JobReqID FROM JobRequirements WHERE JobTitle='Operations Supervisor');

-- ============================================
-- 2. ALLOCATIONS (for approved job requirements)
-- ============================================
INSERT INTO RequirementAllocations (JobReqID, RecruiterID, AllocatedByID, NumPositions, Priority, DueDate, Notes, Status)
VALUES
(@jr1,  3, 2, 3, 'Critical', DATEADD(day, 20, GETDATE()), 'Source via LinkedIn and Naukri. Preference for IIT/NIT grads.', 'Active'),
(@jr2,  3, 2, 2, 'High',     DATEADD(day, 25, GETDATE()), 'Use Behance and Dribbble for outreach.', 'Active'),
(@jr3,  3, 2, 1, 'Medium',   DATEADD(day, 30, GETDATE()), 'Internal referrals preferred.', 'Active'),
(@jr4,  3, 2, 1, 'High',     DATEADD(day, 15, GETDATE()), 'Senior HRBP role.', 'Active'),
(@jr5,  3, 2, 2, 'Medium',   DATEADD(day, 35, GETDATE()), 'Digital native required.', 'Active'),
(@jr10, 3, 2, 4, 'Low',      DATEADD(day, 45, GETDATE()), 'Batch hiring for operations.', 'Active');

-- Get AllocationIDs
DECLARE @al1 INT = (SELECT AllocationID FROM RequirementAllocations WHERE JobReqID=@jr1);
DECLARE @al2 INT = (SELECT AllocationID FROM RequirementAllocations WHERE JobReqID=@jr2);
DECLARE @al3 INT = (SELECT AllocationID FROM RequirementAllocations WHERE JobReqID=@jr3);
DECLARE @al4 INT = (SELECT AllocationID FROM RequirementAllocations WHERE JobReqID=@jr4);
DECLARE @al5 INT = (SELECT AllocationID FROM RequirementAllocations WHERE JobReqID=@jr5);

-- ============================================
-- 3. CANDIDATES (18 records, various stages)
-- ============================================
INSERT INTO Candidates (JobReqID, AllocationID, AddedByID, SourceID, FullName, Email, Phone, Skills, ExperienceYears, CurrentCompany, CurrentSalary, ExpectedSalary, Education, Status, Stage)
VALUES
-- Senior Software Engineers
(@jr1, @al1, 3, 2, 'Arjun Mehta',      'arjun.mehta@email.com',    '9876543210', 'C#, .NET, Azure, SQL Server, React',        6.0,  'TCS',          750000,  1200000, 'B.Tech Computer Science, IIT Bombay', 'Hired',       'Hired'),
(@jr1, @al1, 3, 1, 'Riya Sharma',      'riya.sharma@email.com',     '9876543211', 'Java, Spring Boot, AWS, Microservices',     5.0,  'Infosys',      650000,  1000000, 'B.Tech IT, VIT Vellore',              'Selected',    'PreOffer'),
(@jr1, @al1, 3, 2, 'Karan Patel',      'karan.patel@email.com',     '9876543212', '.NET Core, Angular, SQL, Docker',           4.5,  'Wipro',        600000,   950000, 'MCA, Pune University',                'Selected',    'Interview'),
(@jr1, @al1, 3, 5, 'Sneha Joshi',      'sneha.joshi@email.com',     '9876543213', 'Python, Django, REST APIs, PostgreSQL',     3.5,  'HCL',          480000,   800000, 'B.E. CSE, BITS Pilani',               'Rejected',    'Interview'),
(@jr1, @al1, 3, 1, 'Vikram Singh',     'vikram.singh@email.com',    '9876543214', 'Node.js, React, MongoDB, GraphQL',          4.0,  'Cognizant',    520000,   900000, 'B.Tech CSE, NSIT Delhi',              'Active',      'Screened'),

-- UI/UX Designers
(@jr2, @al2, 3, 2, 'Priya Nair',       'priya.nair@email.com',      '9876543215', 'Figma, Adobe XD, Sketch, Photoshop, CSS',  3.0,  'Zomato',       420000,   700000, 'BDes, NID Ahmedabad',                 'Selected',    'Interview'),
(@jr2, @al2, 3, 9, 'Aditya Kumar',     'aditya.kumar@email.com',    '9876543216', 'UI Design, Illustrator, InVision, Zeplin',  2.5,  'Swiggy',       380000,   650000, 'B.Des Visual Communication, Srishti', 'Active',      'Screened'),
(@jr2, @al2, 3, 3, 'Meera Pillai',     'meera.pillai@email.com',    '9876543217', 'UX Research, Figma, Usability Testing',    2.0,  'Freshworks',   350000,   600000, 'M.Des, IIT Delhi',                    'Active',      'Sourced'),

-- Data Analysts
(@jr3, @al3, 3, 2, 'Rohan Gupta',      'rohan.gupta@email.com',     '9876543218', 'Power BI, SQL Server, Excel, Tableau, Python', 3.0, 'HDFC Bank', 450000,  750000, 'MBA Finance, IIM Kozhikode',           'Selected',    'PreOffer'),
(@jr3, @al3, 3, 1, 'Ananya Das',       'ananya.das@email.com',      '9876543219', 'SQL, Python, Pandas, Tableau, R',           2.5,  'Deloitte',     400000,   680000, 'B.Stat, ISI Kolkata',                 'Active',      'Interview'),

-- HR Business Partner
(@jr4, @al4, 3, 4, 'Kavitha Reddy',    'kavitha.reddy@email.com',   '9876543220', 'Talent Acquisition, HRIS, Employee Relations, PMS', 5.0, 'Hyundai', 750000, 1100000, 'MBA HR, XLRI Jamshedpur',           'Selected',    'Interview'),

-- Digital Marketing
(@jr5, @al5, 3, 2, 'Sameer Khan',      'sameer.khan@email.com',     '9876543221', 'SEO, SEM, Google Ads, Social Media, Analytics', 4.0, 'Myntra',    520000,   850000, 'MBA Marketing, IIM Lucknow',          'Selected',    'PreOffer'),
(@jr5, @al5, 3, 9, 'Divya Menon',      'divya.menon@email.com',     '9876543222', 'Content Marketing, SEO, Email Campaigns, HubSpot', 3.0, 'Nykaa',  400000,   700000, 'BBA Marketing, Christ University',    'Active',      'Screened'),

-- Operations
(@jr10, NULL, 3, 8, 'Rakesh Yadav',    'rakesh.yadav@email.com',    '9876543223', 'Warehouse Management, Inventory, ERP, SAP', 3.0,  'Amazon',       360000,   550000, 'B.Com, Delhi University',             'Active',      'Screened'),
(@jr10, NULL, 3, 8, 'Suresh Babu',     'suresh.babu@email.com',     '9876543224', 'Logistics, Supply Chain, MS Office',        2.0,  'Flipkart',     280000,   480000, 'B.Sc, Osmania University',            'Active',      'Sourced'),
(@jr10, NULL, 3, 8, 'Geeta Sharma',    'geeta.sharma@email.com',    '9876543225', 'Inventory Control, Team Management',        4.0,  'Walmart India', 420000,  650000, 'MBA Operations, Symbiosis',           'Active',      'Sourced'),
(@jr1, @al1, 3, 5, 'Amit Verma',       'amit.verma@email.com',      '9876543226', 'C++, Java, Embedded Systems',               7.0,  'L&T Technology', 900000, 1400000, 'M.Tech CSE, IISc Bangalore',        'Rejected',    'Screened'),
(@jr2, @al2, 3, 4, 'Ishita Banerjee',  'ishita.banerjee@email.com', '9876543227', 'Motion Design, After Effects, UI Animation', 2.0, 'Razorpay',    310000,   550000, 'B.DES, Srishti Manipal',             'Active',      'Sourced');

-- Get CandidateIDs for interview setup
DECLARE @c1  INT = (SELECT CandidateID FROM Candidates WHERE Email='arjun.mehta@email.com');
DECLARE @c2  INT = (SELECT CandidateID FROM Candidates WHERE Email='riya.sharma@email.com');
DECLARE @c3  INT = (SELECT CandidateID FROM Candidates WHERE Email='karan.patel@email.com');
DECLARE @c4  INT = (SELECT CandidateID FROM Candidates WHERE Email='sneha.joshi@email.com');
DECLARE @c5  INT = (SELECT CandidateID FROM Candidates WHERE Email='vikram.singh@email.com');
DECLARE @c6  INT = (SELECT CandidateID FROM Candidates WHERE Email='priya.nair@email.com');
DECLARE @c9  INT = (SELECT CandidateID FROM Candidates WHERE Email='rohan.gupta@email.com');
DECLARE @c10 INT = (SELECT CandidateID FROM Candidates WHERE Email='ananya.das@email.com');
DECLARE @c11 INT = (SELECT CandidateID FROM Candidates WHERE Email='kavitha.reddy@email.com');
DECLARE @c12 INT = (SELECT CandidateID FROM Candidates WHERE Email='sameer.khan@email.com');

-- ============================================
-- 4. INTERVIEWS (12 records with results)
-- ============================================
-- Arjun Mehta - Hired (all rounds completed)
INSERT INTO Interviews (CandidateID, RoundTypeID, InterviewerID, ScheduledByID, InterviewDate, InterviewMode, Venue, Status, Result, Feedback, Rating)
VALUES
(@c1, 1, 4, 3, DATEADD(day,-18,GETDATE()), 'In-Person', 'Conference Room A, Floor 3', 'Completed', 'Pass', 'Excellent communication. Strong HR aptitude. Highly recommended.', 5),
(@c1, 3, 4, 3, DATEADD(day,-15,GETDATE()), 'In-Person', 'Interview Room B, Floor 2', 'Completed', 'Pass', 'Very strong architecture knowledge. Good problem-solving approach.', 5),
(@c1, 4, 2, 3, DATEADD(day,-12,GETDATE()), 'In-Person', 'HR Cabin, Floor 1', 'Completed', 'Pass', 'Salary negotiated. Joining date confirmed.', 5),

-- Riya Sharma - Selected, in PreOffer
(@c2, 1, 4, 3, DATEADD(day,-16,GETDATE()), 'In-Person', 'Conference Room A', 'Completed', 'Pass', 'Good personality. Articulate. Recommended for technical round.', 4),
(@c2, 3, 4, 3, DATEADD(day,-13,GETDATE()), 'Online',    'https://meet.google.com/abc-xyz-123', 'Completed', 'Pass', 'Strong Java skills. Familiar with distributed systems.', 4),

-- Karan Patel - In Interview stage
(@c3, 1, 4, 3, DATEADD(day,-10,GETDATE()), 'In-Person', 'Conference Room B', 'Completed', 'Pass', 'Good candidate. Needs to improve cloud knowledge.', 3),
(@c3, 5, 4, 3, DATEADD(day, 2, GETDATE()), 'Online',    'https://zoom.us/j/123456789',       'Scheduled', NULL, NULL, NULL),

-- Sneha Joshi - Rejected
(@c4, 1, 4, 3, DATEADD(day,-9,GETDATE()), 'In-Person', 'Conference Room A', 'Completed', 'Fail', 'Communication skills below expectations. Poor problem-solving under pressure.', 2),

-- Vikram Singh - Screened
(@c5, 1, 4, 3, DATEADD(day, 3, GETDATE()), 'Online',   'https://teams.microsoft.com/meet/ats', 'Scheduled', NULL, NULL, NULL),

-- Priya Nair - In Interview
(@c6, 1, 4, 3, DATEADD(day,-8,GETDATE()), 'In-Person', 'Design Studio Room', 'Completed', 'Pass', 'Excellent portfolio. Strong UX thinking. Proceed to design test.', 4),
(@c6, 2, 4, 3, DATEADD(day,-5,GETDATE()), 'In-Person', 'Design Studio Room', 'Completed', 'Pass', 'Impressive design test results. Creative and user-centric approach.', 5),

-- Rohan Gupta - PreOffer (all interviews done)
(@c9, 1, 4, 3, DATEADD(day,-14,GETDATE()), 'In-Person', 'Conference Room A', 'Completed', 'Pass', 'Good analytical mind. Strong SQL and BI knowledge.', 4),
(@c9, 3, 4, 3, DATEADD(day,-11,GETDATE()), 'In-Person', 'Finance Director Office', 'Completed', 'Pass', 'Very good. Will fit well in finance analytics team.', 4);

-- ============================================
-- 5. PRE-OFFERS (3 records)
-- ============================================
INSERT INTO PreOffers (CandidateID, JobReqID, PreparedByID, FinalSalary, JoiningDate, ReportingMgr, JobTitle, Department, WorkLocation, AdditionalBenefits, CandidateStatus)
VALUES
(@c2,  @jr1, 3, 950000,  DATEADD(day, 30, GETDATE()), 'Mr. Deepak Nair',    'Senior Software Engineer', 'Information Technology', 'Bangalore HQ', 'Health insurance, PF, 5 days WFH/month, Annual bonus', 'Accepted'),
(@c9,  @jr3, 3, 720000,  DATEADD(day, 25, GETDATE()), 'Ms. Anjali Mehta',   'Data Analyst',             'Finance',                'Mumbai Office', 'Health insurance, PF, Flexi hours', 'Pending'),
(@c12, @jr5, 3, 800000,  DATEADD(day, 35, GETDATE()), 'Mr. Rajiv Kapoor',   'Digital Marketing Manager','Marketing',              'Delhi Office', 'Health insurance, PF, Performance bonus', 'Accepted');

-- ============================================
-- 6. OFFER LETTERS (for pre-offer accepted candidates)
-- ============================================
INSERT INTO OfferLetters (CandidateID, PreOfferID, GeneratedByID, OfferLetterNo, OfferDate, ExpiryDate, FinalSalary, JoiningDate, JobTitle, DepartmentID, ReportingMgr, WorkLocation, OfferStatus)
VALUES
(@c1, NULL, 3, 'OL-2026-0306-1001', DATEADD(day,-10,GETDATE()), DATEADD(day,4,GETDATE()),   1200000, DATEADD(day,14,GETDATE()),  'Senior Software Engineer',   2, 'Mr. Deepak Nair',  'Bangalore HQ', 'Accepted'),
(@c2, (SELECT PreOfferID FROM PreOffers WHERE CandidateID=@c2), 3, 'OL-2026-0306-1002', GETDATE(), DATEADD(day,14,GETDATE()), 950000,  DATEADD(day,30,GETDATE()), 'Senior Software Engineer',   2, 'Mr. Deepak Nair',  'Bangalore HQ', 'Sent'),
(@c12,(SELECT PreOfferID FROM PreOffers WHERE CandidateID=@c12), 3, 'OL-2026-0306-1003', GETDATE(), DATEADD(day,14,GETDATE()), 800000,  DATEADD(day,35,GETDATE()), 'Digital Marketing Manager', 4, 'Mr. Rajiv Kapoor', 'Delhi Office', 'Draft');

-- Mark Arjun Mehta as Hired in Candidates
UPDATE Candidates SET Status='Hired', Stage='Hired' WHERE CandidateID=@c1;

PRINT 'Dummy data inserted successfully!';
PRINT 'Summary:';
PRINT '  Job Requirements: 10';
PRINT '  Allocations:      6';
PRINT '  Candidates:       18';
PRINT '  Interviews:       12';
PRINT '  Pre-Offers:       3';
PRINT '  Offer Letters:    3';
