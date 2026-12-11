import {
  ResponsiveContainer,
  ComposedChart,
  Bar,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
} from 'recharts';

export function CoOccurrenceChart({ data }) {
  return (
    <div className="h-72 w-full">
      <ResponsiveContainer width="100%" height="100%">
        <ComposedChart data={data} margin={{ top: 10, right: 16, left: -10, bottom: 0 }}>
          <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
          <XAxis dataKey="indicatorProfile" tick={{ fontSize: 11, fill: '#475569' }} />
          <YAxis yAxisId="left" tick={{ fontSize: 12, fill: '#475569' }} />
          <YAxis
            yAxisId="right"
            orientation="right"
            unit="%"
            domain={[0, 100]}
            tick={{ fontSize: 12, fill: '#475569' }}
          />
          <Tooltip />
          <Legend wrapperStyle={{ fontSize: 12 }} />
          <Bar
            yAxisId="left"
            dataKey="studentCount"
            name="Students (count)"
            fill="#6366f1"
            radius={[4, 4, 0, 0]}
          />
          <Bar
            yAxisId="left"
            dataKey="soughtTreatmentCount"
            name="Sought Treatment (count)"
            fill="#10b981"
            radius={[4, 4, 0, 0]}
          />
          <Line
            yAxisId="right"
            type="monotone"
            dataKey="treatmentRatePct"
            name="Treatment Rate (%)"
            stroke="#f43f5e"
            strokeWidth={2.5}
            dot={{ r: 4 }}
          />
        </ComposedChart>
      </ResponsiveContainer>
    </div>
  );
}
