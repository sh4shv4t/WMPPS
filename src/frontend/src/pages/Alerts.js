import React, { useState } from 'react';
import {
  Box,
  Typography,
  Card,
  CardContent,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Chip,
  IconButton,
  Tabs,
  Tab,
  Grid,
  Avatar,
  LinearProgress,
} from '@mui/material';
import {
  Visibility as ViewIcon,
  CheckCircle as ResolveIcon,
  Assignment as AssignIcon,
  Warning as WarningIcon,
} from '@mui/icons-material';
import { useQuery } from '@tanstack/react-query';
import { alertAPI } from '../api/services';

const Alerts = () => {
  const [tabValue, setTabValue] = useState(0);

  const { data: alertsResponse, isLoading } = useQuery({
    queryKey: ['alerts'],
    queryFn: () => alertAPI.getAll(),
  });

  const alerts = alertsResponse?.data || [];

  const getPriorityColor = (priority) => {
    switch (priority) {
      case 'critical': return 'error';
      case 'high': return 'warning';
      case 'medium': return 'info';
      case 'low': return 'success';
      default: return 'default';
    }
  };

  const getStatusColor = (status) => {
    switch (status) {
      case 'new': return 'error';
      case 'assigned': return 'warning';
      case 'investigating': return 'info';
      case 'resolved': return 'success';
      case 'false_alarm': return 'default';
      default: return 'default';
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

  const filterAlerts = (status) => {
    if (status === 'all') return alerts || [];
    if (status === 'active') return alerts?.filter(a => ['new', 'assigned', 'investigating'].includes(a.status)) || [];
    return alerts?.filter(a => a.status === status) || [];
  };

  const filteredAlerts = tabValue === 0 ? filterAlerts('all') :
                        tabValue === 1 ? filterAlerts('active') :
                        tabValue === 2 ? filterAlerts('resolved') :
                        filterAlerts('false_alarm');

  const stats = {
    total: alerts?.length || 0,
    active: alerts?.filter(a => ['new', 'assigned', 'investigating'].includes(a.status)).length || 0,
    critical: alerts?.filter(a => a.priority === 'critical').length || 0,
    resolved: alerts?.filter(a => a.status === 'resolved').length || 0,
  };

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Alert Management
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Monitor and manage security alerts
        </Typography>
      </Box>

      {/* Stats Cards */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Total Alerts
              </Typography>
              <Typography variant="h3" fontWeight={700}>
                {stats.total}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Active Alerts
              </Typography>
              <Typography variant="h3" fontWeight={700} color="error.main">
                {stats.active}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Critical Priority
              </Typography>
              <Typography variant="h3" fontWeight={700} color="error.main">
                {stats.critical}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Resolved Today
              </Typography>
              <Typography variant="h3" fontWeight={700} color="success.main">
                {stats.resolved}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Alerts Table */}
      <Card>
        <CardContent>
          <Tabs value={tabValue} onChange={(e, v) => setTabValue(v)} sx={{ mb: 3 }}>
            <Tab label={`All (${stats.total})`} />
            <Tab label={`Active (${stats.active})`} />
            <Tab label={`Resolved (${stats.resolved})`} />
            <Tab label="False Alarms" />
          </Tabs>

          {isLoading && <LinearProgress />}

          <TableContainer>
            <Table>
              <TableHead>
                <TableRow>
                  <TableCell>Alert</TableCell>
                  <TableCell>Type</TableCell>
                  <TableCell>Priority</TableCell>
                  <TableCell>Status</TableCell>
                  <TableCell>Location</TableCell>
                  <TableCell>Description</TableCell>
                  <TableCell>Time</TableCell>
                  <TableCell align="right">Actions</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {filteredAlerts.length > 0 ? (
                  filteredAlerts.map((alert) => (
                    <TableRow key={alert.alert_id} hover>
                      <TableCell>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                          <Avatar sx={{ bgcolor: getPriorityColor(alert.priority) + '.lighter' }}>
                            {getAlertIcon(alert.alert_type)}
                          </Avatar>
                          <Typography variant="caption" fontWeight={600}>
                            #{alert.alert_id?.slice(0, 8)}
                          </Typography>
                        </Box>
                      </TableCell>
                      <TableCell>
                        <Typography variant="body2">
                          {alert.alert_type?.replace(/_/g, ' ').toUpperCase()}
                        </Typography>
                      </TableCell>
                      <TableCell>
                        <Chip
                          label={alert.priority}
                          size="small"
                          color={getPriorityColor(alert.priority)}
                          sx={{ textTransform: 'capitalize' }}
                        />
                      </TableCell>
                      <TableCell>
                        <Chip
                          label={alert.status?.replace(/_/g, ' ')}
                          size="small"
                          color={getStatusColor(alert.status)}
                          variant="outlined"
                          sx={{ textTransform: 'capitalize' }}
                        />
                      </TableCell>
                      <TableCell>
                        <Typography variant="body2" color="text.secondary">
                          {alert.location_description || 'N/A'}
                        </Typography>
                      </TableCell>
                      <TableCell>
                        <Typography variant="caption" color="text.secondary">
                          {alert.description || 'No description'}
                        </Typography>
                      </TableCell>
                      <TableCell>
                        <Typography variant="caption" color="text.secondary">
                          {alert.created_at ? new Date(alert.created_at).toLocaleString() : 'N/A'}
                        </Typography>
                      </TableCell>
                      <TableCell align="right">
                        <IconButton size="small" title="View Details">
                          <ViewIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Assign">
                          <AssignIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Resolve">
                          <ResolveIcon fontSize="small" />
                        </IconButton>
                      </TableCell>
                    </TableRow>
                  ))
                ) : (
                  <TableRow>
                    <TableCell colSpan={8} align="center">
                      <Typography variant="body2" color="text.secondary" py={4}>
                        {isLoading ? 'Loading alerts...' : 'No alerts found'}
                      </Typography>
                    </TableCell>
                  </TableRow>
                )}
              </TableBody>
            </Table>
          </TableContainer>
        </CardContent>
      </Card>
    </Box>
  );
};

export default Alerts;
