import { Database, Layers, ShieldCheck, AlertTriangle } from 'lucide-react';

export function AboutPage() {
  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">
          About This Project
        </h1>
        <p className="mt-1 text-sm text-slate-500">
          Full-stack extension of the SQL-only{' '}
          <span className="font-semibold text-slate-700">
            Student Mental Health Analysis Using MySQL
          </span>{' '}
          project.
        </p>
      </div>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <div className="flex items-center gap-2.5 text-indigo-600">
            <Database className="h-5 w-5" />
            <h2 className="text-base font-semibold text-slate-900">
              3NF MySQL 8.0 Architecture
            </h2>
          </div>
          <p className="mt-2 text-sm leading-relaxed text-slate-600">
            Built directly on <code className="rounded bg-slate-100 px-1 py-0.5 text-xs">student_mental_health_db</code>{' '}
            with 5 normalized tables: <code className="text-xs">raw_survey_responses</code>,{' '}
            <code className="text-xs">courses</code> (37 standardized courses),{' '}
            <code className="text-xs">cgpa_bands</code> (5 ordered ranges),{' '}
            <code className="text-xs">students</code> (101 respondents), and{' '}
            <code className="text-xs">mental_health_responses</code> (1:1 indicators).
          </p>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
          <div className="flex items-center gap-2.5 text-emerald-600">
            <Layers className="h-5 w-5" />
            <h2 className="text-base font-semibold text-slate-900">
              Full-Stack Architecture
            </h2>
          </div>
          <p className="mt-2 text-sm leading-relaxed text-slate-600">
            The Node.js + Express backend uses <code className="text-xs">mysql2/promise</code>{' '}
            connection pooling and parameterized read-only <code className="text-xs">SELECT</code>{' '}
            queries. The React + Vite + Tailwind + Recharts frontend visualizes
            every cohort dynamically without exposing database credentials.
          </p>
        </div>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-sm">
        <div className="flex items-center gap-2.5 text-sky-600">
          <ShieldCheck className="h-5 w-5" />
          <h2 className="text-base font-semibold text-slate-900">
            Data Cleaning & SQL Highlights
          </h2>
        </div>
        <ul className="mt-3 list-disc space-y-1.5 pl-5 text-sm text-slate-600">
          <li>Preserved 1 missing age record as SQL <code className="text-xs">NULL</code> (grouped as <code className="text-xs">Unknown</code> in age charts).</li>
          <li>Standardized mixed timestamp formats, trailing spaces, mixed study-year casing, and 49 raw course variants into 37 clean courses.</li>
          <li>Used CTEs, window functions, and composite secondary indexes verified via <code className="text-xs">EXPLAIN</code>.</li>
        </ul>
      </div>

      <div className="rounded-xl border border-amber-200 bg-amber-50/70 p-5">
        <div className="flex items-center gap-2.5 text-amber-800">
          <AlertTriangle className="h-5 w-5" />
          <h2 className="text-base font-semibold">
            Methodological Scope & Limitations
          </h2>
        </div>
        <p className="mt-2 text-sm leading-relaxed text-amber-900/90">
          This dashboard presents <strong>descriptive statistics only</strong> from
          a cross-sectional sample of <strong>101</strong> survey respondents.
          Self-reported binary indicators do not constitute clinical diagnoses,
          do not establish causal relationships, and should not be generalized
          to all university students—especially in small subgroups (such as{' '}
          <code className="text-xs">n &le; 4</code> in lower CGPA bands).
        </p>
      </div>
    </div>
  );
}
