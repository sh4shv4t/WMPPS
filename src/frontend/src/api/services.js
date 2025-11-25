import axios from './axios';

// Authentication APIs
export const authAPI = {
  login: (credentials) => axios.post('/auth/login', credentials),
  register: (userData) => axios.post('/auth/register', userData),
  logout: () => axios.post('/auth/logout'),
  getCurrentUser: () => axios.get('/auth/me'),
  refreshToken: (refreshToken) => axios.post('/auth/refresh', { refresh_token: refreshToken }),
  getRoles: () => axios.get('/auth/roles'),
};

// Animal APIs
export const animalAPI = {
  getAll: (params) => axios.get('/animals', { params }),
  getById: (id) => axios.get(`/animals/${id}`),
  create: (data) => axios.post('/animals', data),
  update: (id, data) => axios.put(`/animals/${id}`, data),
  delete: (id) => axios.delete(`/animals/${id}`),
  getLocations: (id) => axios.get(`/animals/${id}/locations`),
  addLocation: (id, location) => axios.post(`/animals/${id}/locations`, location),
  getSpecies: () => axios.get('/animals/species'),
};

// Alert APIs
export const alertAPI = {
  getAll: (params) => axios.get('/alerts', { params }),
  getById: (id) => axios.get(`/alerts/${id}`),
  create: (data) => axios.post('/alerts', data),
  update: (id, data) => axios.put(`/alerts/${id}`, data),
  delete: (id) => axios.delete(`/alerts/${id}`),
  acknowledge: (id) => axios.post(`/alerts/${id}/acknowledge`),
  resolve: (id, data) => axios.post(`/alerts/${id}/resolve`, data),
  assign: (id, data) => axios.post(`/alerts/${id}/assign`, data),
  getAssignments: (id) => axios.get(`/alerts/${id}/assignments`),
};

// Ranger APIs
export const rangerAPI = {
  getAll: (params) => axios.get('/rangers', { params }),
  getById: (id) => axios.get(`/rangers/${id}`),
  create: (data) => axios.post('/rangers', data),
  update: (id, data) => axios.put(`/rangers/${id}`, data),
  delete: (id) => axios.delete(`/rangers/${id}`),
  updateLocation: (id, location) => axios.post(`/rangers/${id}/location`, location),
  updateStatus: (id, status) => axios.post(`/rangers/${id}/status`, status),
  getPatrolLogs: (id, params) => axios.get(`/rangers/${id}/patrol-logs`, { params }),
  getTasks: (id, params) => axios.get(`/rangers/${id}/tasks`, { params }),
};

// Incident APIs
export const incidentAPI = {
  getAll: (params) => axios.get('/incidents', { params }),
  getById: (id) => axios.get(`/incidents/${id}`),
  create: (data) => axios.post('/incidents', data),
  update: (id, data) => axios.put(`/incidents/${id}`, data),
  delete: (id) => axios.delete(`/incidents/${id}`),
  uploadEvidence: (id, formData) => 
    axios.post(`/incidents/${id}/evidence`, formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),
  getTimeline: (id) => axios.get(`/incidents/${id}/timeline`),
};

// Analytics APIs
export const analyticsAPI = {
  getDashboardStats: () => axios.get('/analytics/dashboard'),
  getAnimalStats: (params) => axios.get('/analytics/animals', { params }),
  getAlertStats: (params) => axios.get('/analytics/alerts', { params }),
  getIncidentStats: (params) => axios.get('/analytics/incidents', { params }),
  getRangerStats: (params) => axios.get('/analytics/rangers', { params }),
  getGeoStats: (params) => axios.get('/analytics/geo', { params }),
  getTrends: (params) => axios.get('/analytics/trends', { params }),
};

export default {
  auth: authAPI,
  animal: animalAPI,
  alert: alertAPI,
  ranger: rangerAPI,
  incident: incidentAPI,
  analytics: analyticsAPI,
};

