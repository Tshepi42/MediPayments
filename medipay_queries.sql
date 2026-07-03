
-- MediPay: Medical Aid Claims & Payments Database


-- 1. Benefit usage summary per member
SELECT
    m.MemberNo,
    m.MemberName + ' ' + m.MemberSurname AS MemberName,
    bp.PlanName,
    bp.AnnualLimit,
    m.BenefitUsed,
    dbo.fn_RemainingBenefit(m.MemberNo) AS Remaining,
    CAST((m.BenefitUsed / bp.AnnualLimit) * 100 AS DECIMAL(5,1)) AS UsedPercent
FROM Member m
JOIN BenefitPlan bp ON bp.PlanId = m.PlanId
ORDER BY UsedPercent DESC;


-- 2. All claims with member and provider details
SELECT
    c.ClaimId,
    m.MemberName + ' ' + m.MemberSurname AS Member,
    pr.ProviderName,
    pr.Specialty,
    c.ClaimDate,
    c.ClaimAmount,
    c.ClaimStatus,
    c.ClaimReason
FROM Claim c
JOIN Member   m  ON m.MemberNo   = c.MemberNo
JOIN Provider pr ON pr.ProviderId = c.ProviderId
ORDER BY c.ClaimDate DESC;


-- 3. Total payments made per provider
SELECT
    pr.ProviderName,
    pr.Specialty,
    COUNT(p.PaymentId)    AS TotalClaims,
    SUM(p.AmountPaid)     AS TotalPaid
FROM Provider pr
JOIN Claim   c ON c.ProviderId = pr.ProviderId
JOIN Payment p ON p.ClaimId   = c.ClaimId
GROUP BY pr.ProviderName, pr.Specialty
ORDER BY TotalPaid DESC;


-- 4. Monthly claims volume and value (current year)
SELECT
    MONTH(ClaimDate)      AS ClaimMonth,
    COUNT(*)              AS NumberOfClaims,
    SUM(ClaimAmount)      AS TotalClaimed,
    SUM(CASE WHEN ClaimStatus = 'Approved' THEN ClaimAmount ELSE 0 END) AS TotalApproved
FROM Claim
WHERE YEAR(ClaimDate) = YEAR(GETDATE())
GROUP BY MONTH(ClaimDate)
ORDER BY ClaimMonth;


-- 5. Members who have exceeded 80% of their benefit
SELECT
    m.MemberNo,
    m.MemberName + ' ' + m.MemberSurname AS Member,
    m.MemberEmail,
    bp.AnnualLimit,
    m.BenefitUsed,
    dbo.fn_RemainingBenefit(m.MemberNo) AS Remaining
FROM Member m
JOIN BenefitPlan bp ON bp.PlanId = m.PlanId
WHERE m.BenefitUsed >= (bp.AnnualLimit * 0.80);


-- 6. Claims made on behalf of dependants
SELECT
    d.FullName         AS Dependant,
    d.Relationship,
    m.MemberName + ' ' + m.MemberSurname AS PrimaryMember,
    c.ClaimDate,
    c.ClaimAmount,
    c.ClaimStatus,
    pr.ProviderName
FROM Claim c
JOIN Dependant d  ON d.DependantId  = c.DependantId
JOIN Member    m  ON m.MemberNo     = c.MemberNo
JOIN Provider  pr ON pr.ProviderId  = c.ProviderId
WHERE c.DependantId IS NOT NULL;
