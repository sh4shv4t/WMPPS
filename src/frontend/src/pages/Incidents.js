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
  Edit as EditIcon,
  Download as DownloadIcon,
  Warning as WarningIcon,
} from '@mui/icons-material';
import { useQuery } from '@tanstack/react-query';
import { incidentAPI } from '../api/services';

const Incidents = () => {
  const [tabValue, setTabValue] = useState(0);

  const { data: incidentsResponse, isLoading } = useQuery({
    queryKey: ['incidents'],
    queryFn: () => incidentAPI.getAll(),
  });

  const incidents = incidentsResponse?.data || [];

  const getSeverityColor = (severity) => {
    switch (severity) {
      case 'critical': return 'error';
      case 'high': return 'warning';
      case 'medium': return 'info';
      case 'low': return 'success';
      default: return 'default';
    }
  };

  const getStatusColor = (status) => {
    switch (status) {
      case 'reported': return 'warning';
      case 'investigating': return 'info';
      case 'resolved': return 'success';
      case 'closed': return 'default';
      default: return 'default';
    }
  };

  const getIncidentIcon = (type) => {
    switch (type) {
      case 'poaching': return '🔫';
      case 'intrusion_attempt': return '🚪';
      case 'animal_injury': return '🩹';
      case 'property_damage': return '🔨';
      default: return '📋';
    }
  };

  const filterIncidents = (status) => {
    if (status === 'all') return incidents || [];
    return incidents?.filter(i => i.status === status) || [];
  };

  const filteredIncidents = tabValue === 0 ? filterIncidents('all') :
                           tabValue === 1 ? filterIncidents('investigating') :
                           tabValue === 2 ? filterIncidents('resolved') :
                           filterIncidents('closed');

  const stats = {
    total: incidents?.length || 0,
    investigating: incidents?.filter(i => i.status === 'investigating').length || 0,
    high: incidents?.filter(i => i.severity === 'high').length || 0,
    closed: incidents?.filter(i => i.status === 'closed').length || 0,
  };

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Incident Reports
        </Typography>
        <Typography variant="body2" color="text.secondary">
          View and manage incident reports
        </Typography>
      </Box>

      {/* Stats Cards */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Total Incidents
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
                Investigating
              </Typography>
              <Typography variant="h3" fontWeight={700} color="info.main">
                {stats.investigating}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                High Severity
              </Typography>
              <Typography variant="h3" fontWeight={700} color="warning.main">
                {stats.high}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Closed
              </Typography>
              <Typography variant="h3" fontWeight={700} color="success.main">
                {stats.closed}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Incidents Table */}
      <Card>
        <CardContent>
          <Tabs value={tabValue} onChange={(e, v) => setTabValue(v)} sx={{ mb: 3 }}>
            <Tab label={`All (${stats.total})`} />
            <Tab label={`Investigating (${stats.investigating})`} />
            <Tab label="Resolved" />
            <Tab label={`Closed (${stats.closed})`} />
          </Tabs>

          {isLoading && <LinearProgress />}

          <TableContainer>
            <Table>
              <TableHead>
                <TableRow>
                  <TableCell>Incident</TableCell>
                  <TableCell>Type</TableCell>
                  <TableCell>Title</TableCell>
                  <TableCell>Severity</TableCell>
                  <TableCell>Status</TableCell>
                  <TableCell>Location</TableCell>
                  <TableCell>Suspects</TableCell>
                  <TableCell>Arrests</TableCell>
                  <TableCell>Reported</TableCell>
                  <TableCell align="right">Actions</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {filteredIncidents.length > 0 ? (
                  filteredIncidents.map((incident) => (
                    <TableRow key={incident.incident_id} hover>
                      <TableCell>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                          <Avatar sx={{ bgcolor: getSeverityColor(incident.severity) + '.lighter' }}>
                            {getIncidentIcon(incident.incident_type)}
                          </Avatar>
                          <Typography variant="caption" fontWeight={600}>
                            #{incident.incident_id?.slice(0, 8)}
                          </Typography>
                        </Box>
                      </TableCell>
                      <TableCell>
                        <Typography variant="body2">
                          {incident.incident_type?.replace(/_/g, ' ').toUpperCase()}
                        </Typography>
                      </TableCell>
                      <TableCell>
                        <Typography variant="body2" fontWeight={600}>
                          {incident.title}
                        </Typography>
                      </TableCell>
                      <TableCell>
                        <Chip
                          label={incident.severity}
                          size="small"
                          color={getSeverityColor(incident.severity)}
                          sx={{ textTransform: 'capitalize' }}
                        />
                      </TableCell>
                      <TableCell>
                        <Chip
                          label={incident.status}
                          size="small"
                          color={getStatusColor(incident.status)}
                          variant="outlined"
                          sx={{ textTransform: 'capitalize' }}
                        />
                      </TableCell>
                      <TableCell>
                        <Typography variant="caption" color="text.secondary">
                          {incident.location_description || 'N/A'}
                        </Typography>
                      </TableCell>
                      <TableCell align="center">
                        <Chip
                          label={incident.suspects_count || 0}
                          size="small"
                          color={incident.suspects_count > 0 ? 'warning' : 'default'}
                        />
                      </TableCell>
                      <TableCell align="center">
                        <Chip
                          label={incident.arrests_made || 0}
                          size="small"
                          color={incident.arrests_made > 0 ? 'success' : 'default'}
                        />
                        {incident.weapons_found && (
                          <WarningIcon fontSize="small" color="error" sx={{ ml: 1 }} />
                        )}
                      </TableCell>
                      <TableCell>
                        <Typography variant="caption" color="text.secondary">
                          {incident.reported_at ? new Date(incident.reported_at).toLocaleDateString() : 'N/A'}
                        </Typography>
                      </TableCell>
                      <TableCell align="right">
                        <IconButton size="small" title="View Details">
                          <ViewIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Edit">
                          <EditIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Download Report">
                          <DownloadIcon fontSize="small" />
                        </IconButton>
                      </TableCell>
                    </TableRow>
                  ))
                ) : (
                  <TableRow>
                    <TableCell colSpan={10} align="center">
                      <Typography variant="body2" color="text.secondary" py={4}>
                        {isLoading ? 'Loading incidents...' : 'No incidents found'}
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

export default Incidents;
