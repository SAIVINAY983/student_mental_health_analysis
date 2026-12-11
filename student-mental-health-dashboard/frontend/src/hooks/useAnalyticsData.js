import { useCallback, useEffect, useState } from 'react';

export function useAnalyticsData(fetcher, filters) {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const filtersKey = JSON.stringify(filters || {});

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const parsedFilters = JSON.parse(filtersKey);
      const result = await fetcher(parsedFilters);
      setData(result);
    } catch (err) {
      setError(err.message || 'Failed to load analytics data.');
    } finally {
      setLoading(false);
    }
  }, [fetcher, filtersKey]);

  useEffect(() => {
    load();
  }, [load]);

  return { data, loading, error, reload: load };
}
