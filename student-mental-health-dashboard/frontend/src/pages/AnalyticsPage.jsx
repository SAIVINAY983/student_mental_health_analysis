import { useCallback, useState } from 'react';
import { Filter, RotateCcw } from 'lucide-react';
import { analyticsApi } from '../services/api';
import { useAnalyticsData } from '../hooks/useAnalyticsData';
import { ChartCard } from '../components/Common/ChartCard';
import {
  LoadingState,
  ErrorState,
  EmptyState,
} from '../components/Common/StateCards';
import { DisciplineChart } from '../components/Charts/DisciplineChart';
import { AgeStudyYearChart } from '../components/Charts/AgeStudyYearChart';
import { GenderComparisonChart } from '../components/Charts/GenderComparisonChart';

const DISCIPLINE_OPTIONS = [
  'Computing & IT',
  'Engineering',
  'Islamic Studies',
  'Health & Life Sciences',
  'Social Sciences & Humanities',
  'Business & Economics',
  'Languages & Literature',
  'Law',
  'Education & Languages',
  'Natural Sciences',
];

const INITIAL_FILTERS = {
  gender: '',
  study_year: '',
  discipline_group: '',
};

export function AnalyticsPage() {
  const [filters, setFilters] = useState(INITIAL_FILTERS);

  const fetchAnalytics = useCallback(async (activeFilters) => {
    const [summary, coursesData, ageData, mhData, genderData] =
      await Promise.all([
        analyticsApi.getSummary(activeFilters),
        analyticsApi.getCourses(activeFilters),
        analyticsApi.getAge(activeFilters),
        analyticsApi.getMentalHealth(activeFilters),
        analyticsApi.getGender(activeFilters),
      ]);
    return { summary, coursesData, ageData, mhData, genderData };
  }, []);

  const { data, loading, error, reload } = useAnalyticsData(
    fetchAnalytics,
    filters
  );

  const handleFilterChange = (field, value) => {
    setFilters((prev) => ({ ...prev, [field]: value }));
  };

  const handleReset = () => setFilters(INITIAL_FILTERS);

  const hasActiveFilters = Boolean(
    filters.gender || filters.study_year || filters.discipline_group
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">
            Detailed Cohort Analytics
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            Filter survey cohorts dynamically via parameterized MySQL queries.
          </p>
        </div>
        {data?.summary && (
          <span className="rounded-full border border-slate-200 bg-white px-3 py-1 text-xs font-semibold text-slate-700 shadow-xs">
            Filtered Cohort: n = {data.summary.totalStudents}
          </span>
        )}
      </div>

      {/* Filter Bar */}
      <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
        <div className="flex flex-wrap items-end gap-4">
          <div className="flex items-center gap-2 text-sm font-semibold text-slate-700">
            <Filter className="h-4 w-4 text-indigo-600" />
            Filters
          </div>

          <div className="min-w-[150px] flex-1">
            <label
              htmlFor="filter-gender"
              className="block text-xs font-medium text-slate-500"
            >
              Gender
            </label>
            <select
              id="filter-gender"
              value={filters.gender}
              onChange={(e) => handleFilterChange('gender', e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-800 focus:border-indigo-500 focus:outline-none"
            >
              <option value="">All Genders</option>
              <option value="Female">Female</option>
              <option value="Male">Male</option>
            </select>
          </div>

          <div className="min-w-[150px] flex-1">
            <label
              htmlFor="filter-year"
              className="block text-xs font-medium text-slate-500"
            >
              Study Year
            </label>
            <select
              id="filter-year"
              value={filters.study_year}
              onChange={(e) => handleFilterChange('study_year', e.target.value)}
              className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-800 focus:border-indigo-500 focus:outline-none"
            >
              <option value="">All Years (1–4)</option>
              <option value="1">Year 1</option>
              <option value="2">Year 2</option>
              <option value="3">Year 3</option>
              <option value="4">Year 4</option>
            </select>
          </div>

          <div className="min-w-[210px] flex-1">
            <label
              htmlFor="filter-discipline"
              className="block text-xs font-medium text-slate-500"
            >
              Discipline Group
            </label>
            <select
              id="filter-discipline"
              value={filters.discipline_group}
              onChange={(e) =>
                handleFilterChange('discipline_group', e.target.value)
              }
              className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-800 focus:border-indigo-500 focus:outline-none"
            >
              <option value="">All Discipline Groups</option>
              {DISCIPLINE_OPTIONS.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
          </div>

          {hasActiveFilters && (
            <button
              type="button"
              onClick={handleReset}
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-slate-50 px-3 py-2 text-sm font-medium text-slate-700 transition hover:bg-slate-100"
            >
              <RotateCcw className="h-4 w-4" />
              Reset
            </button>
          )}
        </div>
      </div>

      {loading ? (
        <LoadingState />
      ) : error ? (
        <ErrorState message={error} onRetry={reload} />
      ) : data.summary.totalStudents === 0 ? (
        <EmptyState />
      ) : (
        <div className="space-y-6">
          <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
            <ChartCard
              title="Discipline Group Comparison"
              subtitle="Prevalence across standardized academic discipline groups"
            >
              <DisciplineChart data={data.coursesData.byDiscipline} />
            </ChartCard>

            <ChartCard
              title="Age Group Distribution"
              subtitle="Includes 18-19, 20-21, 22-24, and Unknown (missing age)"
            >
              <AgeStudyYearChart data={data.ageData.byAgeGroup} xKey="ageGroup" />
            </ChartCard>
          </div>

          <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
            <ChartCard
              title="Gender × Marital Status Breakdown"
              subtitle="Note: Married subgroup has a small sample size (n=16 overall)"
            >
              <GenderComparisonChart
                data={data.genderData.byGenderMarital.map((row) => ({
                  ...row,
                  gender: `${row.gender} (${row.maritalStatus})`,
                }))}
              />
            </ChartCard>

            <ChartCard
              title="Exact Co-Occurrence Matrix"
              subtitle="All observed combinations of Depression, Anxiety, and Panic Attack"
            >
              <div className="overflow-x-auto">
                <table className="min-w-full divide-y divide-slate-200 text-sm">
                  <thead>
                    <tr className="bg-slate-50 text-left text-xs font-semibold uppercase text-slate-500">
                      <th className="px-3 py-2">Depression</th>
                      <th className="px-3 py-2">Anxiety</th>
                      <th className="px-3 py-2">Panic</th>
                      <th className="px-3 py-2 text-right">Students</th>
                      <th className="px-3 py-2 text-right">% Total</th>
                      <th className="px-3 py-2 text-right">Treated</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {data.mhData.coOccurrenceMatrix.map((row, idx) => (
                      <tr key={idx} className="hover:bg-slate-50">
                        <td className="px-3 py-2 font-medium text-slate-800">
                          {row.depression}
                        </td>
                        <td className="px-3 py-2 text-slate-700">{row.anxiety}</td>
                        <td className="px-3 py-2 text-slate-700">{row.panicAttack}</td>
                        <td className="px-3 py-2 text-right font-semibold text-slate-900">
                          {row.studentCount}
                        </td>
                        <td className="px-3 py-2 text-right text-slate-600">
                          {row.pctOfTotal}%
                        </td>
                        <td className="px-3 py-2 text-right text-emerald-700 font-medium">
                          {row.treatedCount}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </ChartCard>
          </div>
        </div>
      )}
    </div>
  );
}
