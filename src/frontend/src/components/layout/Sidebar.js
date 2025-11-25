import React from 'react';
import {
  Drawer,
  List,
  ListItem,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Box,
  Typography,
  Divider,
  Toolbar,
  useTheme,
} from '@mui/material';
import {
  Dashboard as DashboardIcon,
  Pets as PetsIcon,
  Warning as WarningIcon,
  Security as SecurityIcon,
  Report as ReportIcon,
  Analytics as AnalyticsIcon,
  Settings as SettingsIcon,
} from '@mui/icons-material';
import { useNavigate, useLocation } from 'react-router-dom';

const menuItems = [
  { text: 'Dashboard', icon: <DashboardIcon />, path: '/dashboard' },
  { text: 'Animals', icon: <PetsIcon />, path: '/animals' },
  { text: 'Alerts', icon: <WarningIcon />, path: '/alerts' },
  { text: 'Rangers', icon: <SecurityIcon />, path: '/rangers' },
  { text: 'Incidents', icon: <ReportIcon />, path: '/incidents' },
  { text: 'Analytics', icon: <AnalyticsIcon />, path: '/analytics' },
];

const Sidebar = ({ open, onClose, width, isMobile }) => {
  const navigate = useNavigate();
  const location = useLocation();
  const theme = useTheme();

  const handleNavigate = (path) => {
    navigate(path);
    if (isMobile) {
      onClose();
    }
  };

  const drawer = (
    <Box sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
      {/* Toolbar spacer - matches header height */}
      <Toolbar />
      
      {/* Logo Section */}
      <Box
        sx={{
          p: 3,
          display: 'flex',
          alignItems: 'center',
          gap: 2,
          borderBottom: 1,
          borderColor: 'divider',
          minHeight: 64,
        }}
      >
        <Box
          sx={{
            width: 40,
            height: 40,
            borderRadius: 2,
            background: 'linear-gradient(135deg, #2E7D32 0%, #4CAF50 100%)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'white',
            fontWeight: 700,
            fontSize: '1.25rem',
          }}
        >
          W
        </Box>
        <Box sx={{ flex: 1, minWidth: 0 }}>
          <Typography variant="h6" fontWeight={700} noWrap>
            WMPPS
          </Typography>
          <Typography variant="caption" color="text.secondary" noWrap>
            Wildlife Monitoring
          </Typography>
        </Box>
      </Box>

      {/* Navigation Menu */}
      <List sx={{ flexGrow: 1, px: 2, py: 2 }}>
        {menuItems.map((item) => {
          const isActive = location.pathname === item.path;
          return (
            <ListItem key={item.text} disablePadding sx={{ mb: 0.5 }}>
              <ListItemButton
                onClick={() => handleNavigate(item.path)}
                sx={{
                  borderRadius: 2,
                  px: 2,
                  py: 1.5,
                  backgroundColor: isActive
                    ? theme.palette.mode === 'dark'
                      ? 'rgba(46, 125, 50, 0.2)'
                      : 'rgba(46, 125, 50, 0.1)'
                    : 'transparent',
                  color: isActive ? 'primary.main' : 'text.primary',
                  '&:hover': {
                    backgroundColor: isActive
                      ? theme.palette.mode === 'dark'
                        ? 'rgba(46, 125, 50, 0.3)'
                        : 'rgba(46, 125, 50, 0.15)'
                      : theme.palette.action.hover,
                  },
                }}
              >
                <ListItemIcon
                  sx={{
                    color: isActive ? 'primary.main' : 'text.secondary',
                    minWidth: 40,
                  }}
                >
                  {item.icon}
                </ListItemIcon>
                <ListItemText
                  primary={item.text}
                  primaryTypographyProps={{
                    fontWeight: isActive ? 600 : 400,
                    noWrap: true,
                  }}
                />
              </ListItemButton>
            </ListItem>
          );
        })}
      </List>

      <Divider />

      {/* Footer Section */}
      <Box sx={{ p: 2 }}>
        <ListItemButton
          onClick={() => handleNavigate('/profile')}
          sx={{
            borderRadius: 2,
            px: 2,
            py: 1.5,
            backgroundColor: location.pathname === '/profile'
              ? theme.palette.mode === 'dark'
                ? 'rgba(46, 125, 50, 0.2)'
                : 'rgba(46, 125, 50, 0.1)'
              : 'transparent',
            color: location.pathname === '/profile' ? 'primary.main' : 'text.primary',
            '&:hover': {
              backgroundColor: location.pathname === '/profile'
                ? theme.palette.mode === 'dark'
                  ? 'rgba(46, 125, 50, 0.3)'
                  : 'rgba(46, 125, 50, 0.15)'
                : theme.palette.action.hover,
            },
          }}
        >
          <ListItemIcon sx={{ 
            minWidth: 40,
            color: location.pathname === '/profile' ? 'primary.main' : 'text.secondary',
          }}>
            <SettingsIcon />
          </ListItemIcon>
          <ListItemText 
            primary="Settings" 
            primaryTypographyProps={{
              fontWeight: location.pathname === '/profile' ? 600 : 400,
              noWrap: true,
            }}
          />
        </ListItemButton>
      </Box>
    </Box>
  );

  return (
    <Drawer
      variant={isMobile ? 'temporary' : 'persistent'}
      open={open}
      onClose={onClose}
      sx={{
        width: width,
        flexShrink: 0,
        '& .MuiDrawer-paper': {
          width: width,
          boxSizing: 'border-box',
          borderRight: 1,
          borderColor: 'divider',
          backgroundColor: 'background.paper',
        },
      }}
      ModalProps={{
        keepMounted: true, // Better mobile performance
      }}
    >
      {drawer}
    </Drawer>
  );
};

export default Sidebar;


