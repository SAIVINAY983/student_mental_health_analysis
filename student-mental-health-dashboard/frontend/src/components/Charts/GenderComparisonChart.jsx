import {
  ResponsiveContainer,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
} from 'recharts';

export function GenderComparisonChart({ data }) {
  return (
    <div className="h-72 w-full">
      <ResponsiveContainer width="100%" height="100%">
        <BarChart data={data} margin={{ top: 10, right: 16, left: -10, bottom: 0 }}>
          <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
          <XAxis dataKey="gender" tick={{ fontSize: 12, fill: '#475569' }} />
          <YAxis unit="%" tick={{ fontSize: 12, fill: '#475569' }} domain={[0, 100]} />
          <Tooltip
            formatter={(value, name, props) => [
              `${value}% (n=${props.payload.studentCount})`,
              name,
            ]}
          />
          <Legend wrapperStyle={{ fontSize: 12 }} />
          <Bar dataKey="depressionPct" name="Depression %" fill="#4f46e5" radius={[4, 4, 0, 0]} />
          <Bar dataKey="anxietyPct" name="Anxiety %" fill="#0ea5e9" radius={[4, 4, 0, 0]} />
          <Bar dataKey="panicAttackPct" name="Panic Attack %" fill="#f59e0b" radius={[4, 4, 0, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}
