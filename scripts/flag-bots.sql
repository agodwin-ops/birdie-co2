-- ============================================
-- Birdie — Flag Suspicious Rows
-- ============================================
-- Run AFTER detect-bots.sql confirms suspicious activity.
-- Flags rows for exclusion from research exports.
-- Does NOT delete data — rows are kept for audit trail.
-- ============================================

-- Flag rapid-fire submissions (< 30 seconds apart) from the last 24 hours
UPDATE responses
SET flagged = true
WHERE session_id IN (
  SELECT session_id FROM (
    SELECT
      session_id,
      created_at,
      LAG(created_at) OVER (ORDER BY created_at) AS prev
    FROM responses
    WHERE created_at > NOW() - INTERVAL '24 hours'
  ) t
  WHERE EXTRACT(EPOCH FROM (created_at - prev)) < 30
);

-- Verify how many rows were flagged
SELECT COUNT(*) AS flagged_count FROM responses WHERE flagged = true;

-- ============================================
-- Clean research export (run when analysing data)
-- ============================================
-- SELECT * FROM responses
-- WHERE completed = true
--   AND (flagged = false OR flagged IS NULL)
-- ORDER BY created_at;
