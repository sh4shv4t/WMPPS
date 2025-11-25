import React from 'react';
import {
  Box,
  Grid,
  Card,
  CardContent,
  Typography,
  Chip,
  LinearProgress,
  List,
  ListItem,
  ListItemText,
  Avatar,
  ListItemAvatar,
} from '@mui/material';
import {
  Pets as PetsIcon,
  Warning as WarningIcon,
  Security as SecurityIcon,
  Report as ReportIcon,
  TrendingUp,
  TrendingDown,
  LocationOn,
  GpsFixed as Gps,
} from '@mui/icons-material';
import { useQuery } from '@tanstack/react-query';
import { analyticsAPI } from '../api/services';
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
} from 'recharts';

const StatCard = ({ title, value, icon, trend, trendValue, color, loading }) => (
  <Card sx={{ height: '100%', position: 'relative', overflow: 'visible' }}>
    <CardContent>
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <Box>
          <Typography color="text.secondary" variant="subtitle2" gutterBottom>
            {title}
          </Typography>
          <Typography variant="h3" fontWeight={700} sx={{ mb: 1 }}>
            {loading ? '-' : value}
          </Typography>
          {trend && (
            <Chip
              size="small"
              icon={trend === 'up' ? <TrendingUp fontSize="small" /> : <TrendingDown fontSize="small" />}
              label={trendValue}
              color={trend === 'up' ? 'success' : 'error'}
              sx={{ fontWeight: 600 }}
            />
          )}
        </Box>
        <Box
          sx={{
            width: 56,
            height: 56,
            borderRadius: 2,
            backgroundColor: `${color}.lighter`,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: `${color}.main`,
          }}
        >
          {icon}
        </Box>
      </Box>
    </CardContent>
    {loading && <LinearProgress sx={{ position: 'absolute', bottom: 0, left: 0, right: 0 }} />}
  </Card>
);

const Dashboard = () => {
  const { data: stats, isLoading } = useQuery({
    queryKey: ['dashboardStats'],
    queryFn: () => analyticsAPI.getDashboardStats(),
    refetchInterval: 30000,
  });

  const dashboardStats = stats?.data || {};
  const recentAlerts = dashboardStats.recent_alerts || [];

  // Population trends data (mock data showing last 7 days)
  const populationData = [
    { day: 'Mon', elephants: 12, lions: 6, leopards: 8 },
    { day: 'Tue', elephants: 13, lions: 6, leopards: 7 },
    { day: 'Wed', elephants: 13, lions: 7, leopards: 8 },
    { day: 'Thu', elephants: 14, lions: 7, leopards: 9 },
    { day: 'Fri', elephants: 14, lions: 7, leopards: 9 },
    { day: 'Sat', elephants: 14, lions: 7, leopards: 10 },
    { day: 'Sun', elephants: 14, lions: 7, leopards: 10 },
  ];

  // Alert distribution by priority
  const alertDistribution = [
    { name: 'Critical', value: 2, color: '#d32f2f' },
    { name: 'High', value: 5, color: '#f57c00' },
    { name: 'Medium', value: 4, color: '#fbc02d' },
    { name: 'Low', value: 4, color: '#388e3c' },
  ];

  // Live animal locations
  const liveAnimals = [
    { name: 'Tembo (Elephant)', location: 'Northern Sector', status: 'active', lat: -1.2921, lng: 36.8219 },
    { name: 'Simba (Lion)', location: 'Western Plains', status: 'active', lat: -1.2805, lng: 36.8310 },
    { name: 'Shadow (Leopard)', location: 'Eastern Ridge', status: 'active', lat: -1.2678, lng: 36.8412 },
    { name: 'Tank (Rhino)', location: 'Rhino Sanctuary', status: 'active', lat: -1.3045, lng: 36.8156 },
    { name: 'Flash (Cheetah)', location: 'Central Plains', status: 'active', lat: -1.2556, lng: 36.8523 },
  ];

  const getAlertColor = (priority) => {
    switch (priority) {
      case 'critical': return 'error';
      case 'high': return 'warning';
      case 'medium': return 'info';
      default: return 'success';
    }
  };

  const getAlertIcon = (type) => {
    switch (type) {
      case 'gunshot': return '🔫';
      case 'human_detection': return '👤';
      case 'geofence_breach': return '📍';
      case 'movement_anomaly': return '🔄';
      case 'camera_failure': return '📷';
      default: return '⚠️';
    }
  };

  return (
    <Box>
      {/* Page Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Dashboard
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Wildlife monitoring overview and real-time statistics
        </Typography>
      </Box>

      {/* Stats Grid */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Animals Tracked"
            value={dashboardStats.total_animals || 0}
            icon={<PetsIcon fontSize="large" />}
            trend="up"
            trendValue="+12%"
            color="primary"
            loading={isLoading}
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Active Alerts"
            value={dashboardStats.active_alerts || 0}
            icon={<WarningIcon fontSize="large" />}
            trend="down"
            trendValue="-8%"
            color="error"
            loading={isLoading}
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Rangers on Duty"
            value={dashboardStats.rangers_on_duty || 0}
            icon={<SecurityIcon fontSize="large" />}
            color="success"
            loading={isLoading}
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Incidents (30d)"
            value={dashboardStats.incidents_30d || 0}
            icon={<ReportIcon fontSize="large" />}
            trend="down"
            trendValue="-15%"
            color="warning"
            loading={isLoading}
          />
        </Grid>
      </Grid>

      {/* Main Content Grid */}
      <Grid container spacing={3}>
        {/* Live Monitoring Map */}
        <Grid item xs={12} lg={8}>
          <Card sx={{ height: 500 }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 2 }}>
                Live Animal Monitoring
              </Typography>
              <Box sx={{ height: 420 }}>
                {/* Animal Location List */}
                <Box sx={{ 
                  height: '100%', 
                  overflowY: 'auto',
                  backgroundColor: 'action.hover',
                  borderRadius: 2,
                  p: 2,
                }}>
                  <List>
                    {liveAnimals.map((animal, index) => (
                      <ListItem
                        key={index}
                        sx={{
                          mb: 1,
                          backgroundColor: 'background.paper',
                          borderRadius: 2,
                          border: 1,
                          borderColor: 'divider',
                        }}
                      >
                        <ListItemAvatar>
                          <Avatar sx={{ bgcolor: 'primary.main' }}>
                            <Gps />
                          </Avatar>
                        </ListItemAvatar>
                        <ListItemText
                          primary={
                            <Typography variant="body1" fontWeight={600}>
                              {animal.name}
                            </Typography>
                          }
                          secondary={
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mt: 0.5 }}>
                              <LocationOn fontSize="small" color="action" />
                              <Typography variant="body2" color="text.secondary">
                                {animal.location}
                              </Typography>
                              <Chip 
                                label={animal.status} 
                                size="small" 
                                color="success" 
                                sx={{ ml: 1 }}
                              />
                            </Box>
                          }
                        />
                        <Typography 
                          variant="caption" 
                          color="text.secondary"
                          sx={{ 
                            fontFamily: 'monospace',
                            fontSize: '0.7rem',
                          }}
                        >
                          {animal.lat.toFixed(4)}, {animal.lng.toFixed(4)}
                        </Typography>
                      </ListItem>
                    ))}
                  </List>
                  <Box sx={{ 
                    mt: 2, 
                    p: 2, 
                    backgroundColor: 'info.lighter',
                    borderRadius: 2,
                    textAlign: 'center',
                  }}>
                    <Typography variant="caption" color="text.secondary">
                      📍 Interactive map with real-time GPS tracking will be integrated here
                    </Typography>
                  </Box>
                </Box>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Recent Activity */}
        <Grid item xs={12} lg={4}>
          <Card sx={{ height: 500 }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Recent Alerts
              </Typography>
              <Box sx={{ height: 420, overflowY: 'auto' }}>
                {isLoading ? (
                  <Typography variant="body2" color="text.secondary">
                    Loading activities...
                  </Typography>
                ) : recentAlerts.length > 0 ? (
                  <List>
                    {recentAlerts.slice(0, 10).map((alert) => (
                      <ListItem
                        key={alert.alert_id}
                        sx={{
                          mb: 1,
                          p: 2,
                          borderRadius: 2,
                          backgroundColor: 'action.hover',
                          border: 1,
                          borderColor: 'divider',
                        }}
                      >
                        <ListItemAvatar>
                          <Avatar 
                            sx={{ 
                              bgcolor: getAlertColor(alert.priority) + '.lighter',
                              color: getAlertColor(alert.priority) + '.main',
                            }}
                          >
                            {getAlertIcon(alert.alert_type)}
                          </Avatar>
                        </ListItemAvatar>
                        <ListItemText
                          primary={
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                              <Typography variant="body2" fontWeight={600}>
                                {alert.alert_type.replace(/_/g, ' ').toUpperCase()}
                              </Typography>
                              <Chip 
                                label={alert.priority} 
                                size="small" 
                                color={getAlertColor(alert.priority)}
                                sx={{ textTransform: 'capitalize' }}
                              />
                            </Box>
                          }
                          secondary={
                            <>
                              <Typography variant="caption" color="text.secondary" display="block">
                                {alert.location_description}
                              </Typography>
                              <Typography variant="caption" color="text.secondary">
                                {alert.description}
                              </Typography>
                            </>
                          }
                        />
                      </ListItem>
                    ))}
                  </List>
                ) : (
                  <Typography variant="body2" color="text.secondary">
                    No recent alerts
                  </Typography>
                )}
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Population Trends Chart */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 2 }}>
                Population Trends (Last 7 Days)
              </Typography>
              <Box sx={{ height: 300 }}>
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={populationData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="day" />
                    <YAxis />
                    <Tooltip />
                    <Legend />
                    <Line 
                      type="monotone" 
                      dataKey="elephants" 
                      stroke="#2E7D32" 
                      strokeWidth={2}
                      name="Elephants"
                    />
                    <Line 
                      type="monotone" 
                      dataKey="lions" 
                      stroke="#FFA000" 
                      strokeWidth={2}
                      name="Lions"
                    />
                    <Line 
                      type="monotone" 
                      dataKey="leopards" 
                      stroke="#D32F2F" 
                      strokeWidth={2}
                      name="Leopards"
                    />
                  </LineChart>
                </ResponsiveContainer>
              </Box>
            </CardContent>
          </Card>
        </Grid>

        {/* Alert Distribution Chart */}
        <Grid item xs={12} md={6}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 2 }}>
                Alert Distribution by Priority
              </Typography>
              <Box sx={{ height: 300, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={alertDistribution}
                      cx="50%"
                      cy="50%"
                      labelLine={false}
                      label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="value"
                    >
                      {alertDistribution.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={entry.color} />
                      ))}
                    </Pie>
                    <Tooltip />
                    <Legend />
                  </PieChart>
                </ResponsiveContainer>
              </Box>
              <Box sx={{ mt: 2, display: 'flex', justifyContent: 'space-around', flexWrap: 'wrap', gap: 2 }}>
                {alertDistribution.map((item) => (
                  <Box key={item.name} sx={{ textAlign: 'center' }}>
                    <Typography variant="h4" fontWeight={700} color={item.color}>
                      {item.value}
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      {item.name}
                    </Typography>
                  </Box>
                ))}
              </Box>
            </CardContent>
          </Card>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Dashboard;
