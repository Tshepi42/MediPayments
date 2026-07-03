
-- MediPay: Medical Aid Claims & Payments Database


-- SP 1: Submit a new claim

CREATE PROCEDURE usp_SubmitClaim
    @MemberNo    VARCHAR(6),
    @ProviderId  INT,
    @Amount      DECIMAL(10,2),
    @Reason      VARCHAR(200),
    @DependantId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Make sure the member exists
    IF NOT EXISTS (SELECT 1 FROM Member WHERE MemberNo = @MemberNo)
    BEGIN
        RAISERROR('Member not found.', 16, 1);
        RETURN;
    END

    INSERT INTO Claim (MemberNo, ProviderId, ClaimDate, ClaimAmount, ClaimStatus, ClaimReason, DependantId)
    VALUES (@MemberNo, @ProviderId, GETDATE(), @Amount, 'Pending', @Reason, @DependantId);
END;
GO



-- SP 2: Approve a claim and process payment
-- Rejects automatically if benefit limit exceeded

CREATE PROCEDURE usp_ApproveClaim
    @ClaimId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MemberNo     VARCHAR(6);
    DECLARE @ClaimAmount  DECIMAL(10,2);
    DECLARE @AnnualLimit  DECIMAL(10,2);
    DECLARE @BenefitUsed  DECIMAL(10,2);

    -- Load claim details
    SELECT @MemberNo    = c.MemberNo,
           @ClaimAmount = c.ClaimAmount
    FROM   Claim c
    WHERE  c.ClaimId = @ClaimId;

    -- Load member benefit info
    SELECT @AnnualLimit = bp.AnnualLimit,
           @BenefitUsed = m.BenefitUsed
    FROM   Member m
    JOIN   BenefitPlan bp ON bp.PlanId = m.PlanId
    WHERE  m.MemberNo = @MemberNo;

    -- Reject if this claim would exceed the annual limit
    IF (@BenefitUsed + @ClaimAmount) > @AnnualLimit
    BEGIN
        UPDATE Claim
        SET    ClaimStatus = 'Rejected'
        WHERE  ClaimId = @ClaimId;

        PRINT 'Claim rejected: annual benefit limit would be exceeded.';
        RETURN;
    END

    BEGIN TRANSACTION;

    -- Approve the claim
    UPDATE Claim
    SET    ClaimStatus = 'Approved'
    WHERE  ClaimId = @ClaimId;

    IF @@ERROR <> 0
    BEGIN
        ROLLBACK;
        RETURN;
    END

    -- Record the payment
    INSERT INTO Payment (ClaimId, PaymentDate, AmountPaid)
    VALUES (@ClaimId, GETDATE(), @ClaimAmount);

    IF @@ERROR <> 0
    BEGIN
        ROLLBACK;
        RETURN;
    END

    -- Update member benefit usage
    UPDATE Member
    SET    BenefitUsed = BenefitUsed + @ClaimAmount
    WHERE  MemberNo = @MemberNo;

    IF @@ERROR <> 0
    BEGIN
        ROLLBACK;
        RETURN;
    END

    COMMIT TRANSACTION;
END;
GO



