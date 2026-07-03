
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


-- SP 3: Cursor - email members near their limit
-- (flag members at 80%+ of annual limit)

CREATE PROCEDURE usp_NotifyMembersNearLimit
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MemberName   VARCHAR(100);
    DECLARE @MemberEmail  VARCHAR(150);
    DECLARE @BenefitUsed  DECIMAL(10,2);
    DECLARE @AnnualLimit  DECIMAL(10,2);
    DECLARE @Remaining    DECIMAL(10,2);
    DECLARE @Body         VARCHAR(500);

    DECLARE cur_NearLimit CURSOR FOR
        SELECT m.MemberName,
               m.MemberEmail,
               m.BenefitUsed,
               bp.AnnualLimit
        FROM   Member m
        JOIN   BenefitPlan bp ON bp.PlanId = m.PlanId
        WHERE  m.BenefitUsed >= (bp.AnnualLimit * 0.80);

    OPEN cur_NearLimit;

    FETCH NEXT FROM cur_NearLimit
    INTO @MemberName, @MemberEmail, @BenefitUsed, @AnnualLimit;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Remaining = @AnnualLimit - @BenefitUsed;

        SET @Body = 'Dear ' + @MemberName +
                    ', you have used R' + CAST(@BenefitUsed AS VARCHAR(10)) +
                    ' of your R' + CAST(@AnnualLimit AS VARCHAR(10)) +
                    ' annual benefit. Only R' + CAST(@Remaining AS VARCHAR(10)) +
                    ' remains for this year.';

        PRINT 'To: ' + @MemberEmail;
        PRINT @Body;
      

        FETCH NEXT FROM cur_NearLimit
        INTO @MemberName, @MemberEmail, @BenefitUsed, @AnnualLimit;
    END

    CLOSE cur_NearLimit;
    DEALLOCATE cur_NearLimit;
END;
GO

