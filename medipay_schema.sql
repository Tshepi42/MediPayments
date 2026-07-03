-- ================================================
-- MediPay: Medical Aid Claims & Payments Database
-- 01_schema.sql  |  Create tables
-- ================================================

CREATE TABLE BenefitPlan (
    PlanId      INT IDENTITY(1,1) PRIMARY KEY,
    PlanName    VARCHAR(50)        NOT NULL,
    AnnualLimit DECIMAL(10,2)      NOT NULL
);

CREATE TABLE Member (
    MemberNo        VARCHAR(6)   PRIMARY KEY,
    MemberName      VARCHAR(100) NOT NULL,
    MemberSurname   VARCHAR(100) NOT NULL,
    MemberEmail     VARCHAR(100) NOT NULL,
    MemberPhone     VARCHAR(15)  NULL,
    PlanId          INT          NOT NULL REFERENCES BenefitPlan(PlanId),
    BenefitUsed     DECIMAL(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE Dependant (
    DependantId   INT IDENTITY(1,1) PRIMARY KEY,
    MemberNo      VARCHAR(6)   NOT NULL REFERENCES Member(MemberNo),
    FullName      VARCHAR(100) NOT NULL,
    Relationship  VARCHAR(30)  NOT NULL  -- e.g. Spouse, Child
);

CREATE TABLE Provider (
    ProviderId    INT IDENTITY(1,1) PRIMARY KEY,
    ProviderName  VARCHAR(100) NOT NULL,
    Specialty     VARCHAR(50)  NOT NULL,   -- e.g. GP, Dentist, Specialist
    BankAccount   VARCHAR(20)  NOT NULL
);

CREATE TABLE Claim (
    ClaimId       INT IDENTITY(1,1) PRIMARY KEY,
    MemberNo      VARCHAR(6)      NOT NULL REFERENCES Member(MemberNo),
    ProviderId    INT             NOT NULL REFERENCES Provider(ProviderId),
    ClaimDate     DATETIME        NOT NULL DEFAULT GETDATE(),
    ClaimAmount   DECIMAL(10,2)   NOT NULL,
    ClaimStatus   VARCHAR(10)     NOT NULL DEFAULT 'Pending',  -- Pending, Approved, Rejected
    ClaimReason   VARCHAR(200)    NULL,
    DependantId   INT             NULL REFERENCES Dependant(DependantId)
);

CREATE TABLE Payment (
    PaymentId     INT IDENTITY(1,1) PRIMARY KEY,
    ClaimId       INT             NOT NULL REFERENCES Claim(ClaimId),
    PaymentDate   DATETIME        NOT NULL DEFAULT GETDATE(),
    AmountPaid    DECIMAL(10,2)   NOT NULL
);
