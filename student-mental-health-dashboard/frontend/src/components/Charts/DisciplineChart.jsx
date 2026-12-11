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

export function DisciplineChart({ data }) {
  return (
    <div className="h-80 w-full">
      <ResponsiveContainer width="100%" height="100%">
        <BarChart
          data={data}
          layout="vertical"
          margin={{ top: 5, right: 20, left: 30, bottom: 5 }}
        >
          <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
          <XAxis type="number" unit="%" domain={[0, 100]} tick={{ fontSize: 11, fill: '#475569' }} />
          <YAxis
            type="category"
            dataKey="disciplineGroup"
            width={150}
            tick={{ fontSize: 11, fill: '#334155' }}
          />
          <Tooltip
            formatter={(value, name, props) => [
              `${value}% (n=${props.payload.studentCount})`,
              name,
            ]}
          />
          <Legend wrapperStyle={{ fontSize: 12 }} />
          <Bar dataKey="depressionPct" name="Depression %" fill="#4f46e5" radius={[0, 4, 4, 0]} />
          <Bar dataKey="anxietyPct" name="Anxiety %" fill="#0ea5e9" radius={[0, 4, 4, 0]} />
          <Bar dataKey="panicAttackPct" name="Panic Attack %" fill="#f59e0b" radius={[0, 4, 4, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}
