import { useCallback } from 'react';
import {
  Users,
  HeartPulse,
  Brain,
  Activity,
  ShieldAlert,
  Stethoscope,
} from 'lucide-react';
import { analyticsApi } from '../services/api';
import { useAnalyticsData } from '../hooks/useAnalyticsData';
import { KpiCard } from '../components/Common/KpiCard';
import { ChartCard } from '../components/Common/ChartCard';
import { LoadingState, ErrorState } from '../components/Common/StateCards';
import { GenderComparisonChart } from '../components/Charts/GenderComparisonChart';
import { CgpaBandChart } from '../components/Charts/CgpaBandChart';
import { CoOccurrenceChart } from '../components/Charts/CoOccurrenceChart';
import { AgeStudyYearChart } from '../components/Charts/AgeStudyYearChart';

export function DashboardPage() {
  const fetchDashboard = useCallback(async () => {
    const [summary, genderData, cgpaData, mhData, ageData] = await Promise.all([
      analyticsApi.getSummary(),
      analyticsApi.getGender(),
      analyticsApi.getCgpa(),
      analyticsApi.getMentalHealth(),
      analyticsApi.getAge(),
    ]);
    return { summary, genderData, cgpaData, mhData, ageData };
  }, []);

  const { data, loading, error, reload } = useAnalyticsData(fetchDashboard);

  if (loading) return <LoadingState />;
  if (error) return <ErrorState message={error} onRetry={reload} />;

  const { summary, genderData, cgpaData, mhData, ageData } = data;

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">
            Survey Overview Dashboard
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            Descriptive summary of self-reported student mental health indicators
            from <code className="rounded bg-slate-100 px-1.5 py-0.5 text-xs">student_mental_health_db</code>.
          </p>
        </div>
        <span className="inline-flex items-center rounded-full border border-indigo-200 bg-indigo-50 px-3 py-1 text-xs font-medium text-indigo-700">
          n = {summary.totalStudents} Respondents • {summary.missingAgeCount} Missing Age
        </span>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
        <KpiCard
          title="Total Students Surveyed"
          value={summary.totalStudents}
          subtitle="100% matched to mental health responses"
          icon={Users}
          accent="indigo"
        />
        <KpiCard
          title="Any Indicator Reported"
          value={`${summary.anyIndicatorCount} (${summary.anyIndicatorPct}%)`}
          subtitle="Depression, anxiety, or panic attack"
          icon={Activity}
          accent="rose"
        />
        <KpiCard
          title="Depression Reported"
          value={`${summary.depressionCount} (${summary.depressionPct}%)`}
          subtitle="Self-reported binary indicator"
          icon={Brain}
          accent="indigo"
        />
        <KpiCard
          title="Anxiety Reported"
          value={`${summary.anxietyCount} (${summary.anxietyPct}%)`}
          subtitle="Self-reported binary indicator"
          icon={HeartPulse}
          accent="sky"
        />
        <KpiCard
          title="Panic Attacks Reported"
          value={`${summary.panicAttackCount} (${summary.panicAttackPct}%)`}
          subtitle="Self-reported binary indicator"
          icon={ShieldAlert}
          accent="amber"
        />
        <KpiCard
          title="Sought Specialist Treatment"
          value={`${summary.specialistTreatmentCount} (${summary.specialistTreatmentPct}%)`}
          subtitle="Noticeable treatment-seeking gap"
          icon={Stethoscope}
          accent="emerald"
        />
      </div>

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
        <ChartCard
          title="Indicator Burden & Treatment-Seeking Gap"
          subtitle="Students grouped by number of co-occurring indicators (0–3)"
        >
          <CoOccurrenceChart data={mhData.burden} />
        </ChartCard>

        <ChartCard
          title="Mental Health Indicators by Gender"
          subtitle="Comparison across Female (n=75) and Male (n=26) respondents"
        >
          <GenderComparisonChart data={genderData.byGender} />
        </ChartCard>

        <ChartCard
          title="Mental Health Indicators by CGPA Band"
          subtitle="Ordered numerically from 0 - 1.99 to 3.50 - 4.00 (note: n <= 4 in lower 3 bands)"
        >
          <CgpaBandChart data={cgpaData} />
        </ChartCard>

        <ChartCard
          title="Mental Health Indicators by Year of Study"
          subtitle="Prevalence across academic years 1 through 4"
        >
          <AgeStudyYearChart
            data={ageData.byStudyYear}
            xKey="studyYear"
            labelPrefix="Year "
          />
        </ChartCard>
      </div>
    </div>
  );
}
