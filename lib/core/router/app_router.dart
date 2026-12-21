// File: lib/core/router/app_router.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/screens/following_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/brands/presentation/brands_screens.dart';
import '../../features/community/data/community_models.dart';
import '../../features/community/presentation/communities_screen.dart';
import '../../features/community/presentation/community_chat_screen.dart';
import '../../features/community/presentation/community_detail_screen.dart';
import '../../features/community/presentation/community_form_screen.dart';
import '../../features/community/presentation/community_members_screen.dart';
import '../../features/community/presentation/community_post_screen.dart';
import '../../features/content/presentation/gifts_screen.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/legal/presentation/privacy_policy_screen.dart';
import '../../features/share/deep_link_landing.dart';
import '../../features/account/presentation/screens/referrals_screen.dart';
import '../../features/agency/presentation/agency_screens.dart';
import '../../features/campaigns/presentation/brand/brand_campaigns_screen.dart';
import '../../features/dashboard/presentation/fan_home_screen.dart';
import '../../features/campaigns/presentation/brand/campaign_editor_screen.dart';
import '../../features/campaigns/presentation/brand/campaign_manage_screen.dart';
import '../../features/campaigns/presentation/creator/campaign_detail_screen.dart';
import '../../features/campaigns/presentation/creator/creator_campaigns_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/chat/presentation/conversations_screen.dart';
import '../../features/content/presentation/my_posts_screen.dart';
import '../../features/content/presentation/my_sessions_screen.dart';
import '../../features/creators/presentation/creator_profile_screen.dart';
import '../../features/creators/presentation/creators_screen.dart';
import '../../features/dashboard/presentation/brand_home_screen.dart';
import '../../features/dashboard/presentation/creator_home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/subscription/presentation/plans_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/store/data/store_access.dart';
import '../services/secure_screen.dart';
import '../services/feature_flags.dart';
import '../services/purchase_policy.dart';
import '../../features/auth/presentation/cubits/choose_role_cubit.dart';
import '../../features/auth/presentation/cubits/forgot_password_cubit.dart';
import '../../features/auth/presentation/cubits/login_cubit.dart';
import '../../features/auth/presentation/cubits/register_cubit.dart';
import '../../features/auth/presentation/cubits/status_check_cubit.dart';
import '../../features/auth/presentation/screens/choose_role_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/verification_status_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/shell/presentation/role_shell.dart';
import '../../features/store/presentation/creator/my_products_screen.dart';
import '../../features/store/presentation/creator/product_editor_screen.dart';
import '../../features/store/presentation/creator/store_entry_screen.dart';
import '../../features/store/presentation/creator/store_sales_screen.dart';
import '../../features/store/presentation/shop/library_screen.dart';
import '../../features/store/presentation/shop/product_detail_screen.dart';
import '../../features/store/presentation/shop/store_discover_screen.dart';
import '../../features/store/presentation/shop/store_page_screen.dart';
import '../../features/store/presentation/shop/products_screen.dart';
import '../../features/store/presentation/affiliate/my_affiliate_screen.dart';
import '../../features/store/presentation/analytics/store_analytics_screen.dart';
import '../../features/store/presentation/call/call_screen.dart';
import '../../features/store/presentation/call/talk_experts_screen.dart';
import '../../features/store/presentation/fanbox/fanbox_received_screen.dart';
import '../../features/store/presentation/meet/meet_detail_screen.dart';
import '../../features/store/presentation/meet/meet_room_screen.dart';
import '../../features/store/presentation/meet/meets_screen.dart';
import '../../features/dashboard/presentation/home_search_screen.dart';
import '../../features/store/presentation/call/call_settings_screen.dart';
import '../../features/store/presentation/live/create_live_screen.dart';
import '../../features/store/presentation/live/live_detail_screen.dart';
import '../../features/store/presentation/live/live_discover_screen.dart';
import '../../features/store/presentation/live/live_room_screen.dart';
import '../../features/store/presentation/live/my_lives_screen.dart';
import '../enums/user_role.dart';
import '../guards/profile_gate.dart';
import '../di/injection.dart';
import '../storage/onboarding_store.dart';
import '../theme/app_icons.dart';
import '../../features/store/presentation/commerce/cart_screen.dart';
import '../../features/store/presentation/commerce/checkout_screen.dart';
import '../../features/store/presentation/commerce/my_orders_screen.dart';
import '../../features/store/presentation/commerce/order_placed_screen.dart';
import '../../features/store/presentation/commerce/seller_orders_screen.dart';
import '../../features/store/presentation/commerce/seller_products_screen.dart';
import '../../features/store/presentation/commerce/shop_home_screen.dart';
import '../../features/store/presentation/commerce/shop_product_editor_screen.dart';
import '../../features/store/presentation/commerce/shop_product_screen.dart';
import '../../features/profile/presentation/my_profile_screen.dart';
import 'app_pages.dart';
import 'app_routes.dart';
import 'router_refresh_stream.dart';

class AppRouter {
  AppRouter(this._authBloc);

  final AuthBloc _authBloc;

  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: kDebugMode,
    // Re-check redirects only when something routing depends on changes
    // (signed in/out, role, profile status…) — not on every profile refresh.
    // Refreshing the router on every pull-to-refresh rebuilt the bottom-bar
    // frame mid-frame and crashed with "Duplicate GlobalKey".
    // Also re-check when the admin turns the products shop on/off.
    // …and once the splash has finished writing "fanitt".
    refreshListenable: Listenable.merge([RouterRefreshStream(_authBloc.stream.map(_routeKey).distinct()), FeatureFlags.store, splashDone]),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => AppPages.fade(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => AppPages.fade(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (context, state) => AppPages.fade(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => AppPages.push(
          state,
          BlocProvider(create: (_) => LoginCubit(sl()), child: const LoginScreen()),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => AppPages.push(
          state,
          BlocProvider(create: (_) => RegisterCubit(sl()), child: const RegisterScreen()),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => AppPages.push(
          state,
          BlocProvider(create: (_) => ForgotPasswordCubit(sl()), child: const ForgotPasswordScreen()),
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        pageBuilder: (context, state) => AppPages.push(state, ResetPasswordScreen(token: state.uri.queryParameters['token'])),
      ),
      GoRoute(
        path: AppRoutes.chooseRole,
        pageBuilder: (context, state) => AppPages.fade(
          state,
          BlocProvider(create: (_) => ChooseRoleCubit(sl()), child: const ChooseRoleScreen()),
        ),
      ),
      GoRoute(
        path: AppRoutes.verification,
        pageBuilder: (context, state) => AppPages.fade(
          state,
          BlocProvider(create: (_) => StatusCheckCubit(sl()), child: const VerificationStatusScreen()),
        ),
      ),
      _creatorShell(),
      _brandShell(),
      _agencyShell(),
      _fanShell(),
      ..._appPages(),
    ],
  );

  static GoRoute _page(String path, Widget Function(GoRouterState state) build) => GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => AppPages.push(state, build(state)),
  );

  /// A creator-store page (store, shop, lives, live sessions, communities,
  /// calls, FanBox, affiliate, digital products). Hidden on iPhone for the
  /// first release — any link, banner or notification to it goes back home.
  GoRoute _storePage(String path, Widget Function(GoRouterState state) build) => GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    redirect: (_, _) => PurchasePolicy.showStoreFeatures ? null : _homeRoute(),
    pageBuilder: (context, state) => AppPages.push(state, build(state)),
  );

  /// The signed-in user's home (splash while sign-in isn't known yet).
  String _homeRoute() {
    final auth = _authBloc.state;
    return auth is AuthAuthenticated ? auth.user.role.homeRoute : AppRoutes.splash;
  }

  List<GoRoute> _appPages() => [
    _page(AppRoutes.notifications, (_) => const NotificationsScreen()),
    _page(AppRoutes.plans, (_) => const PlansScreen()),
    _page(AppRoutes.editProfile, (_) => const EditProfileScreen()),
    // SecureScreen = no screenshots / screen recording on money & paid content.
    _page(AppRoutes.wallet, (_) => const SecureScreen(child: WalletScreen())),
    _page(AppRoutes.transactions, (_) => const SecureScreen(child: TransactionsScreen())),
    _page(AppRoutes.referrals, (_) => const ReferralsScreen()),
    _page(AppRoutes.posts, (_) => const MyPostsScreen()),
    _storePage(AppRoutes.sessions, (_) => const MySessionsScreen()),
    _page(AppRoutes.campaignEditorPath, (s) => CampaignEditorScreen(draftId: s.uri.queryParameters['draft'])),
    _page(AppRoutes.campaignDetailPath, (s) => CampaignDetailScreen(campaignId: s.pathParameters['id']!)),
    _page(AppRoutes.manageCampaignPath, (s) => CampaignManageScreen(campaignId: s.pathParameters['id']!)),
    _page(AppRoutes.chatPath, (s) => ChatScreen(conversationId: s.pathParameters['id']!, args: s.extra is ChatArgs ? s.extra! as ChatArgs : null)),
    _page(AppRoutes.creatorProfilePath, (s) => CreatorProfileScreen(slug: s.pathParameters['slug']!)),
    _page(AppRoutes.brands, (_) => const BrandsScreen()),
    _page(AppRoutes.creatorsDirectory, (_) => const CreatorsScreen()),
    // Brand → My campaigns (a page now, not a tab).
    _page(AppRoutes.brandCampaigns, (_) => const BrandCampaignsScreen()),
    _page(AppRoutes.brandProfilePath, (s) => BrandProfileScreen(slug: s.pathParameters['slug']!)),
    _storePage(AppRoutes.communities, (_) => const CommunitiesScreen()),
    _storePage(AppRoutes.communityDetailPath, (s) => CommunityDetailScreen(slug: s.pathParameters['slug']!)),
    _storePage(AppRoutes.communityPostPath, (s) => CommunityPostScreen(postId: s.pathParameters['postId']!)),
    _storePage(AppRoutes.communityForm, (s) => CommunityFormScreen(community: s.extra is Community ? s.extra! as Community : null)),
    _storePage(AppRoutes.communityChat, (s) => s.extra is Community
        ? CommunityChatScreen(community: s.extra! as Community)
        : const CommunitiesScreen()),
    _storePage(AppRoutes.communityMembers, (s) => s.extra is Community
        ? CommunityMembersScreen(community: s.extra! as Community)
        : const CommunitiesScreen()),
    _page(AppRoutes.feed, (_) => const FeedScreen()),
    _page(AppRoutes.following, (_) => const FollowingScreen()),
    _page(AppRoutes.gifts, (_) => const GiftsScreen()),
    _page(AppRoutes.privacyPolicy, (_) => const PrivacyPolicyScreen()),
    _page(AppRoutes.termsOfUse, (_) => const TermsOfUseScreen()),
    // "Please complete your profile" popup — a see-through page over the current screen.
    GoRoute(
      path: AppRoutes.completeProfile,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        child: const CompleteProfilePopup(),
        transitionsBuilder: (context, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    ),
    // Fanitt Store
    _storePage(AppRoutes.store, (_) => const StoreEntryScreen()),
    _storePage(AppRoutes.storeProducts, (_) => const MyProductsScreen()),
    _storePage(AppRoutes.storeProductEditorPath, (s) => ProductEditorScreen(productId: s.uri.queryParameters['id'])),
    _storePage(AppRoutes.storeSales, (_) => const StoreSalesScreen()),
    _storePage(AppRoutes.storePagePath, (s) => StorePageScreen(slug: s.pathParameters['slug']!)),
    _storePage(AppRoutes.storeProductPath, (s) => ProductDetailScreen(productId: s.pathParameters['id']!)),
    _storePage(AppRoutes.library, (_) => const SecureScreen(child: LibraryScreen())),
    _storePage(AppRoutes.stores, (_) => const StoreDiscoverScreen(showBack: true)),
    _storePage(AppRoutes.storeLives, (_) => const MyLivesScreen()),
    // Other creators' lives (Home → Live). Own lives: My store → Stream Live.
    _storePage(LiveDiscoverScreen.route, (_) => const LiveDiscoverScreen()),
    // Communities I own (My store → Community). Discover: AppRoutes.communities.
    _storePage(MyCommunitiesScreen.route, (_) => const MyCommunitiesScreen()),
    // Talk 1:1 with experts — See all (search + categories).
    _storePage(TalkExpertsScreen.route, (_) => const TalkExpertsScreen()),
    _storePage(AppRoutes.storeLiveNew, (state) => CreateLiveScreen(communityId: state.uri.queryParameters['community'])),
    _storePage(AppRoutes.storeCalls, (_) => const CallSettingsScreen()),
    _storePage(AppRoutes.liveDetailPath, (s) => LiveDetailScreen(liveId: s.pathParameters['id']!, invite: s.uri.queryParameters['invite'])),
    _storePage(AppRoutes.liveRoom, (s) => s.extra is LiveRoomArgs ? SecureScreen(child: LiveRoomScreen(args: s.extra! as LiveRoomArgs)) : const StoreDiscoverScreen(showBack: true)),
    _storePage(AppRoutes.storeCallPath, (s) => SecureScreen(child: CallScreen(callId: s.pathParameters['id']!))),
    _storePage(AppRoutes.storeAffiliate, (_) => const MyAffiliateScreen()),
    _storePage(AppRoutes.storeFanbox, (_) => const FanBoxReceivedScreen()),
    _storePage(AppRoutes.storeAnalytics, (_) => const StoreAnalyticsScreen()),
    _storePage(AppRoutes.meets, (_) => const MeetsScreen()),
    _page(AppRoutes.search, (s) => HomeSearchScreen(showFilters: s.uri.queryParameters['filters'] == '1')),
    _page(AppRoutes.savedPosts, (_) => const FeedScreen(savedOnly: true)),
    _page(AppRoutes.postDetailPath, (s) => FeedScreen(postId: s.pathParameters['id'])),
    _storePage(AppRoutes.products, (s) => ProductsScreen(initialCategory: s.uri.queryParameters['category'])),
    _storePage(AppRoutes.meetDetailPath, (s) => MeetDetailScreen(meetId: s.pathParameters['id']!)),
    _storePage(AppRoutes.meetRoom, (s) => s.extra is MeetRoomArgs ? SecureScreen(child: MeetRoomScreen(args: s.extra! as MeetRoomArgs)) : const MeetsScreen()),
    // Fanitt Store — physical products
    _storePage(AppRoutes.shop, (s) => ShopHomeScreen(storeId: s.uri.queryParameters['store'], storeName: s.uri.queryParameters['name'], initialCategory: s.uri.queryParameters['category'])),
    _storePage(AppRoutes.shopCart, (_) => const CartScreen()),
    _storePage(AppRoutes.shopCheckout, (s) => CheckoutScreen(args: s.extra is CheckoutArgs ? s.extra! as CheckoutArgs : const CheckoutArgs())),
    _storePage(AppRoutes.shopOrderPlaced, (s) => s.extra is OrderPlacedArgs ? OrderPlacedScreen(args: s.extra! as OrderPlacedArgs) : const MyShopOrdersScreen()),
    _storePage(AppRoutes.shopOrders, (_) => const MyShopOrdersScreen()),
    _storePage(AppRoutes.shopOrderPath, (s) => ShopOrderDetailScreen(orderId: s.pathParameters['id']!)),
    _storePage(AppRoutes.shopProductPath, (s) => ShopProductScreen(productId: s.pathParameters['id']!)),
    _storePage(AppRoutes.shopProductEditorPath, (s) => ShopProductEditorScreen(productId: s.uri.queryParameters['id'])),
    _storePage(AppRoutes.sellerShopProducts, (_) => const SellerProductsScreen()),
    _storePage(AppRoutes.sellerShopOrders, (s) => SellerOrdersScreen(initialTab: int.tryParse(s.uri.queryParameters['tab'] ?? '') ?? 0)),
    _storePage(AppRoutes.sellerShopOrderPath, (s) => SellerOrderDetailScreen(orderId: s.pathParameters['id']!)),
    // fanitt://open/store — the redirect below sends each role to the right place.
    GoRoute(path: AppRoutes.storeLink, redirect: (_, _) => AppRoutes.splash),
    // Shared links — open the shared item on top of the user's home.
    GoRoute(
      path: AppRoutes.openPath,
      builder: (_, s) => DeepLinkLanding(type: s.pathParameters['type'] ?? '', id: s.pathParameters['id'] ?? ''),
    ),
    // Privacy Policy / Terms — open with or without an account.
    GoRoute(path: AppRoutes.legalPath, builder: (_, s) => LegalScreen(slug: s.pathParameters['slug'] ?? 'privacy-policy')),
  ];

  /// Everything [_redirect] looks at, as one string. Same string = no
  /// reason to re-run the redirects.
  static String _routeKey(AuthState auth) => switch (auth) {
    AuthAuthenticated(:final user) => [
      'in',
      user.id,
      user.role.name,
      user.profileStatus?.name ?? '-',
      user.onboardingCompleted,
      needsProfileCompletion(user),
    ].join('|'),
    _ => auth.runtimeType.toString(),
  };

  /// Just the path (+ query) of a link — an App Link can arrive as the full
  /// https://fanitt.com/open/... address.
  static String _linkPath(Uri uri) => Uri(path: uri.path, query: uri.hasQuery ? uri.query : null).toString();

  String? _redirect(BuildContext context, GoRouterState state) {
    final auth = _authBloc.state;
    final location = state.matchedLocation;
    // Stay on the splash until "fanitt" has been written out.
    if (location == AppRoutes.splash && !splashDone.value) return null;
    final isPublic = AppRoutes.publicRoutes.contains(location);
    // Legal pages are readable by everyone, signed in or not.
    if (location.startsWith('/legal/')) return null;

    switch (auth) {
      case AuthUnknown() || AuthUnreachable():
      // App opened from a shared link while still starting up: remember the
      // link (otherwise it's lost on the way to the splash) and open it once
      // sign-in is known.
        if (location.startsWith('/open/')) PendingDeepLink.value = _linkPath(state.uri);
        return location == AppRoutes.splash ? null : AppRoutes.splash;

      case AuthUnauthenticated():
      // A shared link before sign-in: remember it and open it after.
        if (location.startsWith('/open/')) PendingDeepLink.value = _linkPath(state.uri);
        // First launch: show the intro screens once before sign-in.
        if (!OnboardingStore.seen) {
          return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
        }
        return isPublic ? null : AppRoutes.welcome;

      case AuthAuthenticated(:final user):
      // New accounts that haven't picked a type yet (Google sign-in
      // creates them as fans) choose one first.
        final needsRole = !user.role.isAppRole || (user.role == UserRole.fan && !user.onboardingCompleted);
        if (needsRole) {
          return location == AppRoutes.chooseRole ? null : AppRoutes.chooseRole;
        }
        if (user.profileStatus?.blocksAccess ?? false) {
          return location == AppRoutes.verification ? null : AppRoutes.verification;
        }
        // A shared link that arrived before sign-in — open it now.
        final pending = PendingDeepLink.value;
        if (pending != null) {
          PendingDeepLink.value = null;
          return pending;
        }
        if (location.startsWith('/open/')) return null;
        // Physical-products shop switched off by the admin: shop screens go back home.
        if (!FeatureFlags.storeOn && FeatureFlags.isShopLocation(location)) {
          return user.role.homeRoute;
        }
        // Store tools (go live, calls, products, FanBox, affiliate, sales,
        // analytics) need a live Fanitt Store — otherwise go to the store page.
        if (user.role == UserRole.creator && StoreAccess.isToolLocation(location) && StoreAccess.blocksFor(user.id)) {
          return AppRoutes.store;
        }
        // Incomplete profile: main actions open the "complete your profile" popup instead.
        if (needsProfileCompletion(user) && isProfileLockedLocation(location)) {
          return AppRoutes.completeProfile;
        }
        // App link from the website banner: creators to their store, everyone else to shopping.
        // iPhone (no store yet): straight home.
        if (location == AppRoutes.storeLink && !PurchasePolicy.showStoreFeatures) return user.role.homeRoute;
        if (location == AppRoutes.storeLink) {
          return switch (user.role) {
            UserRole.creator => AppRoutes.store,
            UserRole.fan => AppRoutes.fanHome,
            _ => AppRoutes.stores,
          };
        }
        if (location.startsWith(AppRoutes.appPrefix)) return null;
        if (isPublic || AppRoutes.gateRoutes.contains(location) || !location.startsWith(user.role.routePrefix)) {
          return user.role.homeRoute;
        }
        return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Role areas. Each tab keeps its own navigation stack.
  // ---------------------------------------------------------------------------

  static StatefulShellBranch _branch(String path, Widget screen) {
    return StatefulShellBranch(
      routes: [GoRoute(path: path, pageBuilder: (context, state) => AppPages.tab(state, screen))],
    );
  }

  static StatefulShellRoute _shell(String role, List<ShellDestination> destinations, List<StatefulShellBranch> branches) {
    return StatefulShellRoute.indexedStack(
      // One fixed page key per role and no transition: when the router
      // redirects back to a tab, the existing bottom-bar frame is reused
      // instead of a second copy being built (that crashed with "Duplicate
      // GlobalKey"). The key includes the role, so logging out of one role
      // and into another (fan → creator) builds a fresh frame instead of
      // reusing the old role's one (that crashed with
      // "_lifecycleState == _ElementLifecycle.inactive").
      pageBuilder: (context, state, navigationShell) => NoTransitionPage<void>(
        key: ValueKey('role-shell-$role'),
        child: RoleShell(navigationShell: navigationShell, destinations: destinations),
      ),
      branches: branches,
    );
  }

  StatefulShellRoute _creatorShell() => _shell(
    'creator',
    const [
      ShellDestination('Home', AppIcons.home, AppIcons.homeFilled),
      ShellDestination('Feed', AppIcons.feed, AppIcons.feedFilled),
      ShellDestination('Campaigns', AppIcons.campaigns, AppIcons.campaignsFilled),
      ShellDestination('Messages', AppIcons.messages, AppIcons.messagesFilled),
      ShellDestination('Profile', AppIcons.account, AppIcons.accountFilled),
    ],
    [
      _branch(AppRoutes.creatorHome, const CreatorHomeScreen()),
      _branch(AppRoutes.creatorFeed, const ProfileGatedTab(title: 'Feed', child: FeedScreen())),
      _branch(AppRoutes.creatorCampaigns, const CreatorCampaignsScreen()),
      _branch(AppRoutes.creatorMessages, const ProfileGatedTab(title: 'Messages', child: ConversationsScreen())),
      _branch(AppRoutes.creatorAccount, const MyProfileScreen()),
    ],
  );

  StatefulShellRoute _brandShell() => _shell(
    'brand',
    const [
      ShellDestination('Home', AppIcons.home, AppIcons.homeFilled),
      ShellDestination('Feed', AppIcons.feed, AppIcons.feedFilled),
      ShellDestination('Messages', AppIcons.messages, AppIcons.messagesFilled),
      ShellDestination('Profile', AppIcons.account, AppIcons.accountFilled),
    ],
    [
      _branch(AppRoutes.brandHome, const BrandHomeScreen()),
      // Campaigns is no longer a tab for brands (4 tabs: Home, Feed, Messages,
      // Profile) — it opens as a page from Home / Profile.
      // Tab path stays /brand/creators; the tab is now Feed (see, post, reels,
      // stories). Find creators opens from Home → Quick actions.
      _branch(AppRoutes.brandCreators, const ProfileGatedTab(title: 'Feed', child: FeedScreen())),
      _branch(AppRoutes.brandMessages, const ProfileGatedTab(title: 'Messages', child: ConversationsScreen())),
      _branch(AppRoutes.brandAccount, const MyProfileScreen()),
    ],
  );

  StatefulShellRoute _fanShell() => _shell(
    'fan',
    const [
      ShellDestination('Home', AppIcons.home, AppIcons.homeFilled),
      ShellDestination('Feed', AppIcons.feed, AppIcons.feedFilled),
      ShellDestination('Creators', AppIcons.creators, AppIcons.creatorsFilled),
      ShellDestination('Messages', AppIcons.messages, AppIcons.messagesFilled),
      ShellDestination('Profile', AppIcons.account, AppIcons.accountFilled),
    ],
    [
      _branch(AppRoutes.fanHome, const FanHomeScreen()),
      _branch(AppRoutes.fanFeed, const FeedScreen()),
      // Tab path stays /fan/library; the tab is now Creators (Library is a quick action).
      _branch(AppRoutes.fanLibrary, const CreatorsScreen()),
      _branch(AppRoutes.fanMessages, const ConversationsScreen()),
      _branch(AppRoutes.fanAccount, const MyProfileScreen()),
    ],
  );

  StatefulShellRoute _agencyShell() => _shell(
    'agency',
    const [
      ShellDestination('Dashboard', AppIcons.dashboard, AppIcons.dashboardFilled),
      ShellDestination('Network', AppIcons.network, AppIcons.networkFilled),
      ShellDestination('Earnings', AppIcons.wallet, AppIcons.walletFilled),
      ShellDestination('Profile', AppIcons.account, AppIcons.accountFilled),
    ],
    [
      _branch(AppRoutes.agencyHome, const AgencyHomeScreen()),
      _branch(AppRoutes.agencyNetwork, const AgencyNetworkScreen()),
      _branch(AppRoutes.agencyEarnings, const WalletScreen(title: 'Earnings')),
      _branch(AppRoutes.agencyAccount, const MyProfileScreen()),
    ],
  );
}