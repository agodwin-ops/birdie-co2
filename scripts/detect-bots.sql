-- ============================================
-- Birdie — Bot Detection Queries
-- ============================================
-- Run in: Supabase Dashboard → SQL Editor → New Query
-- Paste this entire file and click Run.
-- ============================================

-- 1. Hourly submission rate — spikes indicate bots
SELECT
  DATE_TRUNC('hour', created_at) AS hour,
  COUNT(*)                        AS total,
  SUM(completed::int)             AS completed,
  ROUND(100.0 * SUM(completed::int) / COUNT(*), 1) AS completion_pct
FROM responses
WHERE created_at > NOW() - INTERVAL '48 hours'
GROUP BY hour
ORDER BY hour DESC;

-- 2. Rapid-fire submissions — pairs < 30 seconds apart
SELECT COUNT(*) AS rapid_fire_pairs
FROM (
  SELECT
    created_at,
    LAG(created_at) OVER (ORDER BY created_at) AS prev
  FROM responses
  WHERE created_at > NOW() - INTERVAL '1 hour'
) t
WHERE EXTRACT(EPOCH FROM (created_at - prev)) < 30;

-- 3. Identical Likert patterns — bots often repeat same values
SELECT
  likert_knowledge,
  likert_confidence,
  COUNT(*) AS count,
  MIN(created_at) AS first_seen,
  MAX(created_at) AS last_seen
FROM responses
WHERE completed = true
  AND created_at > NOW() - INTERVAL '24 hours'
GROUP BY likert_knowledge, likert_confidence
HAVING COUNT(*) > 5
ORDER BY count DESC;

-- 4. Same location spammed in last hour
SELECT
  location_id,
  COUNT(*) AS submissions
FROM responses
WHERE created_at > NOW() - INTERVAL '1 hour'
GROUP BY location_id
HAVING COUNT(*) > 10
ORDER BY submissions DESC;
