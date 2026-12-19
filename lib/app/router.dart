import 'package:go_router/go_router.dart';
import 'package:ilist/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:ilist/features/shopping_items/presentation/pages/create_edit_item_page.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/create_edit_shopping_list_page.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/shopping_list_details_page.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/shopping_lists_page.dart';
import 'package:ilist/features/splash/presentation/pages/app_splash_page.dart';
import 'package:ilist/features/wallet/presentation/pages/wallet_page.dart';

GoRouter createRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) {
          final nextRoute = state.uri.queryParameters['next'] ?? '/';
          return AppSplashPage(targetRoute: nextRoute);
        },
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/',
        name: 'lists',
        builder: (context, state) => const ShoppingListsPage(),
      ),
      GoRoute(
        path: '/wallet',
        name: 'wallet',
        builder: (context, state) => const WalletPage(),
      ),
      GoRoute(
        path: '/lists/new',
        name: 'createList',
        builder: (context, state) => const CreateEditShoppingListPage(),
      ),
      GoRoute(
        path: '/lists/:id/edit',
        name: 'editList',
        builder: (context, state) {
          return CreateEditShoppingListPage(
            listId: state.pathParameters['id']!,
          );
        },
      ),
      GoRoute(
        path: '/lists/:id/items/new',
        name: 'createItem',
        builder: (context, state) {
          return CreateEditItemPage(listId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/lists/:id/items/:itemId/edit',
        name: 'editItem',
        builder: (context, state) {
          return CreateEditItemPage(
            listId: state.pathParameters['id']!,
            itemId: state.pathParameters['itemId']!,
          );
        },
      ),
      GoRoute(
        path: '/lists/:id',
        name: 'listDetails',
        builder: (context, state) {
          return ShoppingListDetailsPage(listId: state.pathParameters['id']!);
        },
      ),
    ],
  );
}
