import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
// import '../../features/auth/presentation/screens/register_screen.dart';
// import '../../features/auth/presentation/screens/forgot_password_screen.dart';
// import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/main/presentation/screens/main_screen.dart';
import '../../features/main/presentation/screens/home_screen.dart';
// import '../../features/main/presentation/screens/invoice_screen.dart';
// import '../../features/main/presentation/screens/transaction_screen.dart';
// import '../../features/main/presentation/screens/profile_screen.dart';
// import '../../features/invoice/presentation/screens/create_invoice_screen.dart';
// import '../../features/invoice/presentation/screens/invoice_detail_screen.dart';
// import '../../features/invoice/presentation/screens/invoice_marketplace_screen.dart';
// import '../../features/transaction/presentation/screens/transaction_detail_screen.dart';
// import '../../features/payment/presentation/screens/payment_screen.dart';
// import '../../features/insurance/presentation/screens/insurance_screen.dart';
// import '../../shared/widgets/loading_screen.dart';
// import '../../shared/widgets/error_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isAuthenticated = authProvider.isAuthenticated;
      final isInitializing = authProvider.isLoading;

      // If still initializing, show loading
      if (isInitializing) {
        return null;
      }

      // If not authenticated and trying to access protected routes
      if (!isAuthenticated && _isProtectedRoute(state.matchedLocation)) {
        return '/onboarding';
      }

      // If authenticated and trying to access auth routes
      if (isAuthenticated && _isAuthRoute(state.matchedLocation)) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Onboarding and Authentication Routes
      GoRoute(
        path: '/',
        redirect: (context, state) => '/onboarding',
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      // GoRoute(
      //   path: '/register',
      //   name: 'register',
      //   builder: (context, state) => const RegisterScreen(),
      // ),
      // GoRoute(
      //   path: '/forgot-password',
      //   name: 'forgot-password',
      //   builder: (context, state) => const ForgotPasswordScreen(),
      // ),
      // GoRoute(
      //   path: '/reset-password',
      //   name: 'reset-password',
      //   builder: (context, state) {
      //     final token = state.queryParameters['token'] ?? '';
      //     return ResetPasswordScreen(token: token);
      //   },
      // ),

      // Main App Routes
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
            // routes: [
            //   GoRoute(
            //     path: 'invoice/:id',
            //     name: 'invoice-detail',
            //     builder: (context, state) {
            //       final invoiceId = state.pathParameters['id']!;
            //       return InvoiceDetailScreen(invoiceId: invoiceId);
            //     },
            //   ),
            // ],
          ),
          // GoRoute(
          //   path: '/invoices',
          //   name: 'invoices',
          //   builder: (context, state) => const InvoiceScreen(),
          //   routes: [
          //     GoRoute(
          //       path: 'create',
          //       name: 'create-invoice',
          //       builder: (context, state) => const CreateInvoiceScreen(),
          //     ),
          //     GoRoute(
          //       path: ':id',
          //       name: 'invoice-detail',
          //       builder: (context, state) {
          //         final invoiceId = state.pathParameters['id']!;
          //         return InvoiceDetailScreen(invoiceId: invoiceId);
          //       },
          //     ),
          //   ],
          // ),
          // GoRoute(
          //   path: '/marketplace',
          //   name: 'marketplace',
          //   builder: (context, state) => const InvoiceMarketplaceScreen(),
          //   routes: [
          //     GoRoute(
          //       path: ':id',
          //       name: 'invoice-detail',
          //       builder: (context, state) {
          //         final invoiceId = state.pathParameters['id']!;
          //         return InvoiceDetailScreen(invoiceId: invoiceId);
          //       },
          //     ),
          //   ],
          // ),
          // GoRoute(
          //   path: '/transactions',
          //   name: 'transactions',
          //   builder: (context, state) => const TransactionScreen(),
          //   routes: [
          //     GoRoute(
          //       path: ':id',
          //       name: 'transaction-detail',
          //       builder: (context, state) {
          //         final transactionId = state.pathParameters['id']!;
          //         return TransactionDetailScreen(transactionId: transactionId);
          //       },
          //     ),
          //   ],
          // ),
          // GoRoute(
          //   path: '/payment',
          //   name: 'payment',
          //   builder: (context, state) => const PaymentScreen(),
          // ),
          // GoRoute(
          //   path: '/insurance',
          //   name: 'insurance',
          //   builder: (context, state) => const InsuranceScreen(),
          // ),
          // GoRoute(
          //   path: '/profile',
          //   name: 'profile',
          //   builder: (context, state) => const ProfileScreen(),
          // ),
        ],
      ),

      // Error Routes
      // GoRoute(
      //   path: '/error',
      //   name: 'error',
      //   builder: (context, state) {
      //     final error = state.queryParameters['message'] ?? 'An error occurred';
      //     return ErrorScreen(message: error);
      //   },
      // ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found: ${state.matchedLocation}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  static bool _isProtectedRoute(String location) {
    return location.startsWith('/home') ||
        location.startsWith('/invoices') ||
        location.startsWith('/marketplace') ||
        location.startsWith('/transactions') ||
        location.startsWith('/payment') ||
        location.startsWith('/insurance') ||
        location.startsWith('/profile');
  }

  static bool _isAuthRoute(String location) {
    return location.startsWith('/onboarding') ||
        location.startsWith('/login') ||
        location.startsWith('/register') ||
        location.startsWith('/forgot-password') ||
        location.startsWith('/reset-password');
  }
}
