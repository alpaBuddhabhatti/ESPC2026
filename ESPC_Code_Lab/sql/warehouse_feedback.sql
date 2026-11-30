-- Run in Warehouse only after confirming the latest AI notebook succeeded and its printed run ID matches the status below.
SELECT * FROM [lh_espc26_retail].silver.customer_feedback_run_status;
IF (SELECT COUNT(*) FROM [lh_espc26_retail].silver.customer_feedback_run_status) <> 1
 OR NOT EXISTS (SELECT 1 FROM [lh_espc26_retail].silver.customer_feedback_run_status WHERE status='succeeded' AND run_id IS NOT NULL)
 THROW 50001, 'Feedback status invalid', 1;
IF (SELECT COUNT(*) FROM [lh_espc26_retail].silver.customer_feedback_enriched) <> 8
 OR (SELECT COUNT(DISTINCT feedback_id) FROM [lh_espc26_retail].silver.customer_feedback_enriched) <> 8
 OR EXISTS (SELECT 1 FROM [lh_espc26_retail].silver.customer_feedback_enriched f CROSS JOIN [lh_espc26_retail].silver.customer_feedback_run_status s LEFT JOIN [lh_espc26_retail].silver.products p ON f.product_id=p.product_id WHERE p.product_id IS NULL OR f.feedback_text IS NULL OR TRIM(f.feedback_text)='' OR f.sentiment IS NULL OR TRIM(f.sentiment)='' OR f.summary IS NULL OR TRIM(f.summary)='' OR f.review_status IS NULL OR f.review_status<>'pending' OR f.enrichment_run_id IS NULL OR f.enrichment_run_id<>s.run_id)
 THROW 50002, 'Feedback validation failed', 1;
IF OBJECT_ID('gold.customer_feedback','U') IS NULL
 CREATE TABLE gold.customer_feedback AS SELECT feedback_id,product_id,feedback_text,sentiment,summary,review_status FROM [lh_espc26_retail].silver.customer_feedback_enriched;
ELSE
BEGIN
 BEGIN TRY
 BEGIN TRANSACTION;
 DELETE FROM gold.customer_feedback;
 INSERT INTO gold.customer_feedback (feedback_id,product_id,feedback_text,sentiment,summary,review_status) SELECT feedback_id,product_id,feedback_text,sentiment,summary,review_status FROM [lh_espc26_retail].silver.customer_feedback_enriched;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH;
END;
