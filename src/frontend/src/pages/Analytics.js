import React from 'react';
import {
  Box,
  Typography,
  Card,
  CardContent,
  Grid,
  LinearProgress,
} from '@mui/material';
import {
  LineChart,
  Line,
  BarChart,
  Bar,
  PieChart,
  Pie,
  Cell,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
  AreaChart,
  Area,
} from 'recharts';
import { useQuery } from '@tanstack/react-query';
import { analyticsAPI } from '../api/services';

const Analytics = () => {
  const { data: analyticsResponse, isLoading } = useQuery({
    queryKey: ['analytics'],
    queryFn: () => analyticsAPI.getDashboardStats(),
  });

  const analytics = analyticsResponse?.data || {};

  // Mock data for charts (replace with real API data)
  const alertTrendData = [
    { month: 'Jan', alerts: 45, resolved: 40 },
    { month: 'Feb', alerts: 52, resolved: 48 },
    { month: 'Mar', alerts: 38, resolved: 35 },
    { month: 'Apr', alerts: 65, resolved: 58 },
    { month: 'May', alerts: 48, resolved: 45 },
    { month: 'Jun', alerts: 55, resolved: 52 },
  ];

  const incidentTypeData = [
    { name: 'Poaching', value: 12, color: '#EF5350' },
    { name: 'Intrusion', value: 8, color: '#FF9800' },
    { name: 'Animal Injury', value: 15, color: '#FFEB3B' },
    { name: 'Property Damage', value: 5, color: '#4CAF50' },
  ];

  const rangerActivityData = [
    { ranger: 'John Doe', patrols: 28, incidents: 5, alerts: 12 },
    { ranger: 'Jane Smith', patrols: 32, incidents: 8, alerts: 15 },
    { ranger: 'Mike Wilson', patrols: 25, incidents: 3, alerts: 9 },
    { ranger: 'Sarah Brown', patrols: 30, incidents: 6, alerts: 14 },
    { ranger: 'Tom Davis', patrols: 22, incidents: 4, alerts: 8 },
  ];

  const animalPopulationData = [
    { species: 'Elephants', count: 420, trend: 2.5 },
    { species: 'Lions', count: 130, trend: -1.2 },
    { species: 'Leopards', count: 90, trend: 3.1 },
    { species: 'Rhinos', count: 45, trend: 1.8 },
    { species: 'Buffalo', count: 320, trend: 0.5 },
  ];

  const responseTimeData = [
    { week: 'Week 1', avgTime: 12, target: 15 },
    { week: 'Week 2', avgTime: 10, target: 15 },
    { week: 'Week 3', avgTime: 14, target: 15 },
    { week: 'Week 4', avgTime: 9, target: 15 },
    { week: 'Week 5', avgTime: 11, target: 15 },
  ];

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Analytics & Reports
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Comprehensive insights and trends
        </Typography>
      </Box>

      {isLoading && <LinearProgress sx={{ mb: 3 }} />}

      {/* Charts Grid */}
      <Grid container spacing={3}>
        {/* Alert Trends */}
        <Grid item xs={12} lg={8}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Alert Trends (Last 6 Months)
              </Typography>
              <Box sx={{ height: 300, mt: 2 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <AreaChart data={alertTrendData}>
                    <defs>
                      <linearGradient id="colorAlerts" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="5%" stopColor="#FF9800" stopOpacity={0.8}/>
                        <stop offset="95%" stopColor="#FF9800" stopOpacity={0}/>
                      </linearGradient>
                      <linearGradient id="colorResolved" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="5%" stopColor="#4CAF50" stopOpacity={0.8}/>
                        <stop offset="95%" stopColor="#4CAF50" stopOpacity={0}/>
                      </linearGradient>
                    </defs>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="month" />
                    <YAxis />
                    <Tooltip />
                    <Legend />
                    <Area 
                      type="monotone" 
                      dataKey="alerts" 
                      stroke="#FF9800" 
                      fillOpacity={1} 
                      fill="url(#colorAlerts)" 
                      name="Total Alerts"
                    />
                    <Area 
                      type="monotone" 
                      dataKey="resolved" 
                      stroke="#4CAF50" 
                      fillOpacity={1} 
                      fill="url(#colorResolved)" 
                      name="Resolved"
                    />
                  </AreaChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Incident Type Distribution */}
        <Grid item xs={12} lg={4}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Incident Types
              </Typography>
              <Box sx={{ height: 300, mt: 2 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={incidentTypeData}
                      cx="50%"
                      cy="50%"
                      labelLine={false}
                      label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="value"
                    >
                      {incidentTypeData.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={entry.color} />
                      ))}
                    </Pie>
                    <Tooltip />
                  </PieChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Ranger Activity */}
        <Grid item xs={12} lg={6}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Ranger Activity (This Month)
              </Typography>
              <Box sx={{ height: 300, mt: 2 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={rangerActivityData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="ranger" />
                    <YAxis />
                    <Tooltip />
                    <Legend />
                    <Bar dataKey="patrols" fill="#2196F3" name="Patrols" />
                    <Bar dataKey="incidents" fill="#FF9800" name="Incidents" />
                    <Bar dataKey="alerts" fill="#EF5350" name="Alerts" />
                  </BarChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Response Time */}
        <Grid item xs={12} lg={6}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Average Response Time (Minutes)
              </Typography>
              <Box sx={{ height: 300, mt: 2 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={responseTimeData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="week" />
                    <YAxis />
                    <Tooltip />
                    <Legend />
                    <Line 
                      type="monotone" 
                      dataKey="avgTime" 
                      stroke="#2196F3" 
                      strokeWidth={3}
                      name="Avg Response Time"
                      activeDot={{ r: 8 }}
                    />
                    <Line 
                      type="monotone" 
                      dataKey="target" 
                      stroke="#4CAF50" 
                      strokeDasharray="5 5"
                      name="Target"
                    />
                  </LineChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Animal Population */}
        <Grid item xs={12}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Animal Population Status
              </Typography>
              <Box sx={{ height: 300, mt: 2 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={animalPopulationData} layout="horizontal">
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis type="number" />
                    <YAxis dataKey="species" type="category" width={100} />
                    <Tooltip 
                      content={({ active, payload }) => {
                        if (active && payload && payload.length) {
                          return (
                            <Box sx={{ 
                              bgcolor: 'background.paper', 
                              p: 2, 
                              border: 1, 
                              borderColor: 'divider',
                              borderRadius: 1 
                            }}>
                              <Typography variant="subtitle2">{payload[0].payload.species}</Typography>
                              <Typography variant="body2" color="text.secondary">
                                Count: {payload[0].value}
                              </Typography>
                              <Typography 
                                variant="body2" 
                                color={payload[0].payload.trend > 0 ? 'success.main' : 'error.main'}
                              >
                                Trend: {payload[0].payload.trend > 0 ? '+' : ''}{payload[0].payload.trend}%
                              </Typography>
                            </Box>
                          );
                        }
                        return null;
                      }}
                    />
                    <Legend />
                    <Bar 
                      dataKey="count" 
                      fill="#4CAF50" 
                      name="Population Count"
                      radius={[0, 4, 4, 0]}
                    />
                  </BarChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Summary Stats */}
        <Grid item xs={12}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Key Performance Indicators
              </Typography>
              <Grid container spacing={3} sx={{ mt: 1 }}>
                <Grid item xs={12} sm={6} md={3}>
                  <Box sx={{ textAlign: 'center', p: 2 }}>
                    <Typography variant="h4" fontWeight={700} color="primary.main">
                      89%
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      Alert Resolution Rate
                    </Typography>
                  </Box>
                </Grid>
                <Grid item xs={12} sm={6} md={3}>
                  <Box sx={{ textAlign: 'center', p: 2 }}>
                    <Typography variant="h4" fontWeight={700} color="success.main">
                      11.5
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      Avg Response Time (min)
                    </Typography>
                  </Box>
                </Grid>
                <Grid item xs={12} sm={6} md={3}>
                  <Box sx={{ textAlign: 'center', p: 2 }}>
                    <Typography variant="h4" fontWeight={700} color="info.main">
                      96%
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      Ranger Availability
                    </Typography>
                  </Box>
                </Grid>
                <Grid item xs={12} sm={6} md={3}>
                  <Box sx={{ textAlign: 'center', p: 2 }}>
                    <Typography variant="h4" fontWeight={700} color="warning.main">
                      -15%
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      Incidents vs Last Month
                    </Typography>
                  </Box>
                </Grid>
              </Grid>
            </CardContent>
          </Card>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Analytics;
