# Supabase Database Schema - Visual Overview

## 📊 Entity Relationship Diagram

```
┌─────────────────┐
│   auth.users    │ (Supabase managed)
│  (Built-in)     │
└────────┬────────┘
         │
         │ extends
         ▼
┌─────────────────┐
│  public.users   │
├─────────────────┤
│ • id (PK)       │◄──────────┐
│ • email         │           │
│ • name          │           │
│ • created_at    │           │
└─────────────────┘           │
         │                    │
         │ owns               │ owns
         │                    │
    ┌────┴────┐          ┌────┴──────────┐
    ▼         ▼          ▼               ▼
┌──────────┐  ┌─────────────────┐  ┌──────────┐
│ resumes  │  │ job_descriptions│  │ contacts │
├──────────┤  ├─────────────────┤  ├──────────┤
│• id (PK) │  │• id (PK)        │  │• id (PK) │
│• user_id │  │• user_id (FK)   │  │• user_id │
│• file_   │  │• title          │  │• name    │
│  name    │  │• company        │  │• email   │
│• parsed_ │  │• jd_text        │  │• title   │
│  text    │  │• extracted_     │  │• company │
│• skills[]│  │  skills (JSONB) │  │• source  │
│• uploaded│  │• status (enum)  │  │• notes   │
│  _at     │  │• applied_at     │  │• created │
└────┬─────┘  │• created_at     │  │  _at     │
     │        │• updated_at     │  └──────────┘
     │        └────────┬────────┘
     │                 │
     │                 │ has one
     │                 ▼
     │        ┌─────────────────┐
     │        │  applications   │
     │        ├─────────────────┤
     │        │• id (PK)        │
     └───────►│• job_id (FK)    │
              │• resume_id (FK) │◄─────┐
              │• tailored_cv    │      │
              │• cover_letter   │      │
              │• status         │      │
              │• created_at     │      │
              │• updated_at     │      │
              └─────────────────┘      │
                                       │
              ┌────────────────────────┘
              │
         References resume used
         for this application
```

## 🔐 Row Level Security Policies

### Policy Matrix

| Table              | SELECT | INSERT | UPDATE | DELETE | Policy Rule                 |
|--------------------|--------|--------|--------|--------|-----------------------------|
| users              | ✅     | ❌     | ✅     | ❌     | auth.uid() = id             |
| resumes            | ✅     | ✅     | ✅     | ✅     | auth.uid() = user_id        |
| job_descriptions   | ✅     | ✅     | ✅     | ✅     | auth.uid() = user_id        |
| applications       | ✅     | ✅     | ✅     | ✅     | auth.uid() = job.user_id    |
| contacts           | ✅     | ✅     | ✅     | ✅     | auth.uid() = user_id        |

**Legend:**
- ✅ = Policy enabled (users can perform this action on their own data)
- ❌ = Policy not enabled (action prevented)

## 🎯 Data Flow Examples

### User Signup Flow
```
1. User signs up via app
   ↓
2. Supabase Auth creates record in auth.users
   ↓
3. Trigger fires: handle_new_user()
   ↓
4. Auto-creates profile in public.users
   ↓
5. User can now create resumes, jobs, etc.
```

### Job Application Flow
```
1. User uploads resume
   → INSERT into resumes table
   ↓
2. User adds job description
   → INSERT into job_descriptions table
   ↓
3. AI extracts skills (app-side)
   → UPDATE job_descriptions.extracted_skills
   ↓
4. User generates tailored CV & cover letter
   → INSERT into applications table
   → Links to job_id and resume_id
   ↓
5. User changes job status
   → UPDATE job_descriptions.status
   → Trigger updates updated_at timestamp
```

### Job Deletion Cascade
```
User deletes a job
   ↓
DELETE job_descriptions WHERE id = 'xxx'
   ↓
CASCADE: Auto-deletes related applications
   ↓
Resume remains (not cascade deleted)
```

### User Deletion Cascade
```
User deletes account
   ↓
DELETE auth.users WHERE id = 'xxx'
   ↓
CASCADE: Deletes public.users profile
   ↓
CASCADE: Deletes all resumes
   ↓
CASCADE: Deletes all job_descriptions
   ↓
CASCADE: Deletes all applications
   ↓
CASCADE: Deletes all contacts
```

## 📈 Performance Optimizations

### Indexes Created

```sql
-- Foreign key indexes (faster joins)
idx_resumes_user_id
idx_job_descriptions_user_id
idx_applications_job_id
idx_applications_resume_id
idx_contacts_user_id

-- Query optimization indexes
idx_job_descriptions_status           -- For kanban filtering
idx_job_descriptions_updated_at       -- For sorting (DESC)
idx_job_descriptions_user_status      -- Composite for user+status queries
```

### Query Performance Estimates

| Query Type                          | Index Used                        | Est. Rows | Performance |
|-------------------------------------|-----------------------------------|-----------|-------------|
| Get all jobs for user               | idx_job_descriptions_user_id      | 1-1000    | Fast ⚡     |
| Get jobs by status (kanban)         | idx_job_descriptions_user_status  | 1-100     | Very Fast ⚡⚡ |
| Get resumes for user                | idx_resumes_user_id               | 1-10      | Very Fast ⚡⚡ |
| Get application for specific job    | idx_applications_job_id           | 0-1       | Very Fast ⚡⚡ |
| Sort jobs by updated_at             | idx_job_descriptions_updated_at   | 1-1000    | Fast ⚡     |

## 🔄 Automatic Behaviors

### Triggers

1. **handle_updated_at()**
   - Fires on: UPDATE of job_descriptions or applications
   - Action: Sets `updated_at = NOW()`
   - Purpose: Track last modification time automatically

2. **handle_new_user()**
   - Fires on: INSERT into auth.users
   - Action: Creates corresponding record in public.users
   - Purpose: Auto-create user profile with name from metadata

### Constraints

1. **Status Enum Check**
   ```sql
   status CHECK (status IN ('wishlist', 'applied', 'interview', 'offer', 'rejected'))
   ```
   - Ensures only valid statuses can be set
   - Prevents typos and invalid data

2. **Foreign Key Cascades**
   - `resumes.user_id` → `ON DELETE CASCADE`
   - `job_descriptions.user_id` → `ON DELETE CASCADE`
   - `applications.job_id` → `ON DELETE CASCADE`
   - `applications.resume_id` → `ON DELETE SET NULL`

## 💾 Storage Estimates

### Expected Data Sizes (per user)

| Table            | Avg Rows | Avg Row Size | Total Size (100 users) |
|------------------|----------|--------------|------------------------|
| users            | 1        | 100 bytes    | 10 KB                  |
| resumes          | 3        | 5 KB         | 1.5 MB                 |
| job_descriptions | 50       | 10 KB        | 50 MB                  |
| applications     | 20       | 20 KB        | 40 MB                  |
| contacts         | 10       | 500 bytes    | 500 KB                 |
| **Total**        |          |              | **~92 MB**             |

**Supabase Free Tier**: 500 MB database storage (supports ~500 users)

## 🧪 Sample Queries

### Get User's Kanban Board
```sql
SELECT 
  status,
  COUNT(*) as count,
  json_agg(
    json_build_object(
      'id', id,
      'title', title,
      'company', company,
      'updated_at', updated_at
    )
    ORDER BY updated_at DESC
  ) as jobs
FROM job_descriptions
WHERE user_id = auth.uid()
GROUP BY status;
```

### Get Job with Application Details
```sql
SELECT 
  jd.*,
  app.tailored_cv,
  app.cover_letter,
  r.file_name as resume_name
FROM job_descriptions jd
LEFT JOIN applications app ON app.job_id = jd.id
LEFT JOIN resumes r ON r.id = app.resume_id
WHERE jd.id = 'xxx' AND jd.user_id = auth.uid();
```

### Get Recently Updated Jobs
```sql
SELECT *
FROM job_descriptions
WHERE user_id = auth.uid()
ORDER BY updated_at DESC
LIMIT 10;
```

---

**This diagram and reference should be kept updated as the schema evolves!**
