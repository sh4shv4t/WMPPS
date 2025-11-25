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
  TextField,
  InputAdornment,
  Grid,
  Avatar,
  LinearProgress,
} from '@mui/material';
import {
  Search as SearchIcon,
  Visibility as ViewIcon,
  Edit as EditIcon,
  GpsFixed as GpsIcon,
} from '@mui/icons-material';
import { useQuery } from '@tanstack/react-query';
import { animalAPI } from '../api/services';

const Animals = () => {
  const [searchTerm, setSearchTerm] = useState('');

  const { data: animalsResponse, isLoading } = useQuery({
    queryKey: ['animals'],
    queryFn: () => animalAPI.getAll(),
  });

  const animals = animalsResponse?.data || [];

  const getHealthColor = (status) => {
    switch (status?.toLowerCase()) {
      case 'healthy': return 'success';
      case 'injured': return 'warning';
      case 'sick': return 'error';
      default: return 'default';
    }
  };

  const filteredAnimals = animals?.filter((animal) =>
    animal.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    animal.tag_number?.toLowerCase().includes(searchTerm.toLowerCase())
  ) || [];

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Animal Tracking
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Monitor and track wildlife in real-time
        </Typography>
      </Box>

      {/* Stats Cards */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Total Animals
              </Typography>
              <Typography variant="h3" fontWeight={700}>
                {animals?.length || 0}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Healthy
              </Typography>
              <Typography variant="h3" fontWeight={700} color="success.main">
                {animals?.filter(a => a.health_status === 'healthy').length || 0}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Need Attention
              </Typography>
              <Typography variant="h3" fontWeight={700} color="warning.main">
                {animals?.filter(a => a.health_status !== 'healthy').length || 0}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <Card>
            <CardContent>
              <Typography color="text.secondary" variant="subtitle2">
                Species Types
              </Typography>
              <Typography variant="h3" fontWeight={700}>
                {new Set(animals?.map(a => a.species_id)).size || 0}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Search */}
      <Card sx={{ mb: 3 }}>
        <CardContent>
          <TextField
            fullWidth
            placeholder="Search by name or tag number..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            InputProps={{
              startAdornment: (
                <InputAdornment position="start">
                  <SearchIcon />
                </InputAdornment>
              ),
            }}
          />
        </CardContent>
      </Card>

      {/* Animals Table */}
      <Card>
        <CardContent>
          <Typography variant="h6" fontWeight={600} gutterBottom>
            Tracked Animals ({filteredAnimals.length})
          </Typography>
          {isLoading && <LinearProgress sx={{ mt: 2 }} />}
          
          <TableContainer sx={{ mt: 2 }}>
            <Table>
              <TableHead>
                <TableRow>
                  <TableCell>Animal</TableCell>
                  <TableCell>Tag Number</TableCell>
                  <TableCell>Species</TableCell>
                  <TableCell>Age</TableCell>
                  <TableCell>Sex</TableCell>
                  <TableCell>Health Status</TableCell>
                  <TableCell>Notes</TableCell>
                  <TableCell align="right">Actions</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {filteredAnimals.length > 0 ? (
                  filteredAnimals.map((animal) => (
                    <TableRow key={animal.animal_id} hover>
                      <TableCell>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                          <Avatar sx={{ bgcolor: 'primary.main' }}>
                            {animal.name?.charAt(0).toUpperCase()}
                          </Avatar>
                          <Typography fontWeight={600}>
                            {animal.name || 'Unknown'}
                          </Typography>
                        </Box>
                      </TableCell>
                      <TableCell>
                        <Chip 
                          label={animal.tag_number || 'N/A'} 
                          size="small" 
                          variant="outlined"
                        />
                      </TableCell>
                      <TableCell>{animal.species_id || 'Unknown'}</TableCell>
                      <TableCell>{animal.age ? `${animal.age} years` : 'N/A'}</TableCell>
                      <TableCell>
                        <Chip 
                          label={animal.sex || 'Unknown'} 
                          size="small"
                          color={animal.sex === 'male' ? 'info' : 'secondary'}
                        />
                      </TableCell>
                      <TableCell>
                        <Chip
                          label={animal.health_status || 'Unknown'}
                          size="small"
                          color={getHealthColor(animal.health_status)}
                        />
                      </TableCell>
                      <TableCell>
                        <Typography variant="caption" color="text.secondary">
                          {animal.notes || 'No notes'}
                        </Typography>
                      </TableCell>
                      <TableCell align="right">
                        <IconButton size="small" title="View Details">
                          <ViewIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Track Location">
                          <GpsIcon fontSize="small" />
                        </IconButton>
                        <IconButton size="small" title="Edit">
                          <EditIcon fontSize="small" />
                        </IconButton>
                      </TableCell>
                    </TableRow>
                  ))
                ) : (
                  <TableRow>
                    <TableCell colSpan={8} align="center">
                      <Typography variant="body2" color="text.secondary" py={4}>
                        {isLoading ? 'Loading animals...' : 'No animals found'}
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

export default Animals;
