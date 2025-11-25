import React from 'react';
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
  Grid,
  Avatar,
  LinearProgress,
  List,
  ListItem,
  ListItemText,
  ListItemAvatar,
} from '@mui/material';
import {
  Visibility as ViewIcon,
  Call as CallIcon,
  LocationOn as LocationIcon,
  CheckCircle as OnlineIcon,
} from '@mui/icons-material';
import { useQuery } from '@tanstack/react-query';
import { rangerAPI } from '../api/services';
import axios from '../api/axios';

const Rangers = () => {
  const { data: rangersResponse, isLoading: loadingRangers } = useQuery({
    queryKey: ['rangers'],
    queryFn: () => rangerAPI.getAll(),
  });

  const { data: patrolsResponse, isLoading: loadingPatrols } = useQuery({
    queryKey: ['patrols'],
    queryFn: () => axios.get('/rangers/patrols'),
  });

  const rangers = rangersResponse?.data || [];
  const patrols = patrolsResponse?.data || [];

  const getStatusColor = (status) => {
    switch (status) {
      case 'available': return 'success';
      case 'on_patrol': return 'info';
      case 'busy': return 'warning';
      case 'offline': return 'default';
      default: return 'default';
    }
  };

  const stats = {
    total: rangers?.length || 0,
    onDuty: rangers?.filter(r => r.on_duty).length || 0,
    available: rangers?.filter(r => r.availability_status === 'available').length || 0,
    onPatrol: rangers?.filter(r => r.availability_status === 'on_patrol').length || 0,
  };

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Ranger Management
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Track and coordinate ranger activities
        </Typography>
      </Box>

      {/* Stats Cards */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Total Rangers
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
                On Duty
              </Typography>
              <Typography variant="h3" fontWeight={700} color="success.main">
                {stats.onDuty}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Available
              </Typography>
              <Typography variant="h3" fontWeight={700} color="success.main">
                {stats.available}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                On Patrol
              </Typography>
              <Typography variant="h3" fontWeight={700} color="info.main">
                {stats.onPatrol}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      <Grid container spacing={3}>
        {/* Rangers Table */}
        <Grid item xs={12} lg={7}>
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Active Rangers ({rangers?.length || 0})
              </Typography>
              {loadingRangers && <LinearProgress sx={{ mt: 2 }} />}

              <TableContainer sx={{ mt: 2 }}>
                <Table>
                  <TableHead>
                    <TableRow>
                      <TableCell>Ranger</TableCell>
                      <TableCell>Badge</TableCell>
                      <TableCell>Status</TableCell>
                      <TableCell>On Duty</TableCell>
                      <TableCell align="right">Actions</TableCell>
                    </TableRow>
                  </TableHead>
                  <TableBody>
                    {rangers && rangers.length > 0 ? (
                      rangers.map((ranger) => (
                        <TableRow key={ranger.ranger_id} hover>
                          <TableCell>
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                              <Avatar sx={{ bgcolor: 'primary.main' }}>
                                {ranger.user?.full_name?.charAt(0).toUpperCase() || 'R'}
                              </Avatar>
                              <Box>
                                <Typography fontWeight={600}>
                                  {ranger.user?.full_name || 'Unknown'}
                                </Typography>
                                <Typography variant="caption" color="text.secondary">
                                  {ranger.user?.email}
                                </Typography>
                              </Box>
                            </Box>
                          </TableCell>
                          <TableCell>
                            <Chip
                              label={ranger.badge_number}
                              size="small"
                              variant="outlined"
                            />
                          </TableCell>
                          <TableCell>
                            <Chip
                              label={ranger.availability_status?.replace(/_/g, ' ')}
                              size="small"
                              color={getStatusColor(ranger.availability_status)}
                              icon={<OnlineIcon />}
                              sx={{ textTransform: 'capitalize' }}
                            />
                          </TableCell>
                          <TableCell>
                            <Chip
                              label={ranger.on_duty ? 'Yes' : 'No'}
                              size="small"
                              color={ranger.on_duty ? 'success' : 'default'}
                            />
                          </TableCell>
                          <TableCell align="right">
                            <IconButton size="small" title="View Details">
                              <ViewIcon fontSize="small" />
                            </IconButton>
                            <IconButton size="small" title="Track Location">
                              <LocationIcon fontSize="small" />
                            </IconButton>
                            <IconButton size="small" title="Contact">
                              <CallIcon fontSize="small" />
                            </IconButton>
                          </TableCell>
                        </TableRow>
                      ))
                    ) : (
                      <TableRow>
                        <TableCell colSpan={5} align="center">
                          <Typography variant="body2" color="text.secondary" py={4}>
                            {loadingRangers ? 'Loading rangers...' : 'No rangers found'}
                          </Typography>
                        </TableCell>
                      </TableRow>
                    )}
                  </TableBody>
                </Table>
              </TableContainer>
            </CardContent>
          </Card>
        </Grid>

        {/* Recent Patrols */}
        <Grid item xs={12} lg={5}>
          <Card sx={{ height: '100%' }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Recent Patrol Logs
              </Typography>
              {loadingPatrols && <LinearProgress sx={{ mt: 2 }} />}

              <List sx={{ mt: 2 }}>
                {patrols && patrols.length > 0 ? (
                  patrols.slice(0, 8).map((patrol) => (
                    <ListItem
                      key={patrol.patrol_id}
                      sx={{
                        mb: 1,
                        bgcolor: 'action.hover',
                        borderRadius: 2,
                        border: 1,
                        borderColor: 'divider',
                      }}
                    >
                      <ListItemAvatar>
                        <Avatar sx={{ bgcolor: 'info.main' }}>
                          {patrol.ranger?.badge_number?.charAt(0) || 'P'}
                        </Avatar>
                      </ListItemAvatar>
                      <ListItemText
                        primary={
                          <Typography variant="body2" fontWeight={600}>
                            {patrol.ranger?.user?.full_name || 'Unknown Ranger'}
                          </Typography>
                        }
                        secondary={
                          <>
                            <Typography variant="caption" color="text.secondary" display="block">
                              {patrol.observations || 'No observations'}
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              {patrol.start_time ? new Date(patrol.start_time).toLocaleString() : 'N/A'}
                            </Typography>
                          </>
                        }
                      />
                    </ListItem>
                  ))
                ) : (
                  <Typography variant="body2" color="text.secondary" textAlign="center" py={4}>
                    {loadingPatrols ? 'Loading patrol logs...' : 'No patrol logs found'}
                  </Typography>
                )}
              </List>
            </CardContent>
          </Card>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Rangers;
