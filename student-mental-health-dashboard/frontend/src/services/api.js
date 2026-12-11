const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api';

function buildQueryString(filters = {}) {
  const params = new URLSearchParams();
  Object.entries(filters).forEach(([key, value]) => {
    if (value !== undefined && value !== null && value !== '') {
      params.append(key, String(value));
    }
  });
  const qs = params.toString();
  return qs ? `?${qs}` : '';
}

async function fetchApi(path, filters) {
  const response = await fetch(`${API_BASE_URL}${path}${buildQueryString(filters)}`);
  const payload = await response.json().catch(() => null);

  if (!response.ok || !payload?.success) {
    const message =
      payload?.error?.message || `Request failed (${response.status})`;
    throw new Error(message);
  }

  return payload.data;
}

export const analyticsApi = {
  getSummary: (filters) => fetchApi('/dashboard/summary', filters),
  getGender: (filters) => fetchApi('/analytics/gender', filters),
  getCourses: (filters) => fetchApi('/analytics/courses', filters),
  getAge: (filters) => fetchApi('/analytics/age', filters),
  getCgpa: (filters) => fetchApi('/analytics/cgpa', filters),
  getMentalHealth: (filters) => fetchApi('/analytics/mental-health', filters),
  getTreatment: (filters) => fetchApi('/analytics/treatment', filters),
};
