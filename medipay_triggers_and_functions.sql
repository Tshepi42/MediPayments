
-- MediPay: Medical Aid Claims & Payments Database


-- TRIGGER: Automatically update the  BenefitUsed when claim approved

CREATE TRIGGER trg_UpdateBenefitUsed
ON Claim
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Only fire when status changes to Approved
    UPDATE m
    SET    m.BenefitUsed = (
               SELECT ISNULL(SUM(c.ClaimAmount), 0)
               FROM   Claim c
               WHERE  c.MemberNo    = m.MemberNo
               AND    c.ClaimStatus = 'Approved'
           )
    FROM   Member m
    JOIN   INSERTED i ON i.MemberNo = m.MemberNo
    JOIN   DELETED  d ON d.ClaimId  = i.ClaimId
    WHERE  i.ClaimStatus = 'Approved'
    AND    d.ClaimStatus <> 'Approved';
END;
GO



-- FUNCTION 1: Get remaining benefit for a member

CREATE FUNCTION fn_RemainingBenefit (@MemberNo VARCHAR(6))
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Remaining DECIMAL(10,2);

    SELECT @Remaining = bp.AnnualLimit - m.BenefitUsed
    FROM   Member m
    JOIN   BenefitPlan bp ON bp.PlanId = m.PlanId
    WHERE  m.MemberNo = @MemberNo;

    RETURN ISNULL(@Remaining, 0.00);
END;
GO


-- FUNCTION 2: Total paid out to a provider 

CREATE FUNCTION fn_ProviderPayments (@ProviderId INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        c.ClaimId,
        c.ClaimDate,
        c.MemberNo,
        p.AmountPaid
    FROM   Claim c
    JOIN   Payment p ON p.ClaimId = c.ClaimId
    WHERE  c.ProviderId  = @ProviderId
    AND    c.ClaimStatus = 'Approved' --approved claims only 
);
GO
