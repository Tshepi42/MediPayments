
-- MediPay: Medical Aid Claims & Payments Database


-- Benefit Plans
INSERT INTO BenefitPlan (PlanName, AnnualLimit) VALUES
('Essential',  15000.00),
('Standard',   30000.00),
('Comprehensive', 60000.00);

-- Members
INSERT INTO Member (MemberNo, MemberName, MemberSurname, MemberEmail, MemberPhone, PlanId, BenefitUsed) VALUES
('M001','Tshimologo', 'Shiko','shikot@gmail.com', '0821234567', 2, 8500.00),
('M002', 'Sibusiso',  'Maphengu', 'sibusisom@gmail.com', '0839876543', 1, 12000.00),
('M003', 'Nel',  'Viljoen','viljoennel@outlook.com', '0764561234', 3, 22000.00),
('M004', 'Thabang', 'Moela',  'thabangm@gmail.com', '0811234567', 2, 0.00),
('M005', 'Shriyaan', 'Naidoo', 'shriyaann@webmail.co.za','0729876543', 1, 14200.00);

-- Dependants
INSERT INTO Dependant (MemberNo, FullName, Relationship) VALUES
('M001', 'Bongani Shiko',  'Spouse'),
('M001', 'Zoe Shiko',      'Child'),
('M003', 'Gerhard Viljoen',  'Spouse'),
('M005', 'Ravi Naidoo',      'Spouse');

-- Providers
INSERT INTO Provider (ProviderName, Specialty, BankAccount) VALUES
('Dr. S. Patel',          'GP',         '1234567890'),
('Smile Dental Studio',   'Dentist',    '0987654321'),
('Joburg Eye Institute',  'Specialist', '1122334455'),
('Dr. M. Van Zyl',        'GP',         '5566778899'),
('PhysioPlus Clinic',     'Physio',     '9988776655');

-- Claims
INSERT INTO Claim (MemberNo, ProviderId, ClaimDate, ClaimAmount, ClaimStatus, ClaimReason, DependantId) VALUES
('M001', 1, '2025-01-10', 650.00,  'Approved', 'Flu consultation',         NULL),
('M001', 2, '2025-02-14', 2100.00, 'Approved', 'Dental fillings',          1),
('M002', 1, '2025-01-22', 650.00,  'Approved', 'Blood pressure follow-up', NULL),
('M002', 4, '2025-03-05', 780.00,  'Rejected', 'Cosmetic procedure',       NULL),
('M003', 3, '2025-02-28', 4500.00, 'Approved', 'Eye surgery consult',      NULL),
('M003', 5, '2025-04-10', 1200.00, 'Pending',  'Physiotherapy session',    3),
('M004', 1, '2025-04-18', 650.00,  'Approved', 'General check-up',         NULL),
('M005', 1, '2025-03-12', 650.00,  'Approved', 'Diabetes follow-up',       NULL),
('M005', 2, '2025-04-01', 950.00,  'Pending',  'Dental x-rays',            4);

-- Payments (only for approved claims)
INSERT INTO Payment (ClaimId, PaymentDate, AmountPaid) VALUES
(1, '2025-01-13', 650.00),
(2, '2025-02-17', 2100.00),
(3, '2025-01-25', 650.00),
(5, '2025-03-03', 4500.00),
(7, '2025-04-21', 650.00),
(8, '2025-03-15', 650.00);
