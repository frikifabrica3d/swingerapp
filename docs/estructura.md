# Estructura del Proyecto (lib/)

lib/
├─ main.dart
├─ firebase_options.dart
│
├─ app/
│ ├─ app.dart
│ ├─ router/
│ │ ├─ app_router.dart
│ │ ├─ route_paths.dart
│ │ └─ guards.dart
│ ├─ di/
│ │ ├─ providers.dart
│ │ └─ firebase_providers.dart
│ ├─ bootstrap/
│ │ ├─ firebase_bootstrap.dart
│ │ └─ app_startup.dart
│ └─ interceptors/
│   ├─ auth_interceptor.dart
│   └─ logging_interceptor.dart
│
├─ core/
│ ├─ l10n/
│ │ ├─ app_localizations.dart
│ │ └─ arb/
│ │   ├─ app_en.arb
│ │   └─ app_es.arb
│ ├─ constants/
│ │ ├─ app_constants.dart
│ │ ├─ firestore_paths.dart
│ │ ├─ storage_paths.dart
│ │ └─ analytics_events.dart
│ ├─ config/
│ │ ├─ env.dart
│ │ └─ flavor.dart
│ ├─ errors/
│ │ ├─ failure.dart
│ │ ├─ exceptions.dart
│ │ └─ error_mapper.dart
│ ├─ logging/
│ │ ├─ logger.dart
│ │ └─ crashlytics_reporter.dart
│ ├─ network/
│ │ ├─ connectivity_service.dart
│ │ └─ retry_policy.dart
│ ├─ theme/
│ │ ├─ app_theme.dart
│ │ ├─ color_tokens.dart
│ │ └─ typography.dart
│ ├─ utils/
│ │ ├─ date_time_utils.dart
│ │ ├─ validators.dart
│ │ ├─ debouncer.dart
│ │ └─ pagination.dart
│ └─ widgets/
│   ├─ app_scaffold.dart
│   ├─ empty_state.dart
│   ├─ error_state.dart
│   └─ loading_state.dart
│
├─ shared/
│ ├─ models/
│ │ ├─ user_id.dart
│ │ ├─ paged_result.dart
│ │ ├─ geo_point.dart
│ │ └─ media_asset.dart
│ ├─ services/
│ │ ├─ image_picker_service.dart
│ │ ├─ media_upload_service.dart
│ │ ├─ permissions_service.dart
│ │ ├─ local_cache_service.dart
│ │ └─ deep_link_service.dart
│ ├─ widgets/
│ │ ├─ avatar.dart
│ │ ├─ primary_button.dart
│ │ ├─ app_text_field.dart
│ │ ├─ network_image_cached.dart
│ │ ├─ confirm_dialog.dart
│ │ └─ bottom_nav_shell.dart
│ └─ extensions/
│   ├─ context_x.dart
│   ├─ string_x.dart
│   └─ async_x.dart
│
└─ features/
  ├─ analytics/
  │ ├─ data/
  │ │ ├─ datasources/
  │ │ │ ├─ firebase_analytics_datasource.dart
  │ │ │ └─ crashlytics_datasource.dart
  │ │ ├─ models/
  │ │ │ └─ analytics_event_model.dart
  │ │ └─ repositories/
  │ │   └─ analytics_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ analytics_event.dart
  │ │ ├─ repositories/
  │ │ │ └─ analytics_repository.dart
  │ │ └─ usecases/
  │ │   ├─ log_event.dart
  │ │   ├─ set_user_properties.dart
  │ │   └─ log_screen_view.dart
  │ └─ presentation/
  │   └─ providers/
  │     └─ analytics_controller.dart
  │
  ├─ auth/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ auth_user_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ firebase_auth_datasource.dart
  │ │ │ └─ auth_local_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ auth_mapper.dart
  │ │ └─ repositories/
  │ │   └─ auth_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ auth_user.dart
  │ │ ├─ repositories/
  │ │ │ └─ auth_repository.dart
  │ │ └─ usecases/
  │ │   ├─ sign_in.dart
  │ │   ├─ sign_up.dart
  │ │   ├─ sign_out.dart
  │ │   └─ observe_auth_state.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ auth_state_provider.dart
  │   │ └─ auth_controller.dart
  │   ├─ pages/
  │   │ ├─ sign_in_page.dart
  │   │ └─ sign_up_page.dart
  │   └─ widgets/
  │     └─ auth_form.dart
  │
  ├─ onboarding/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ onboarding_progress_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ onboarding_firestore_datasource.dart
  │ │ │ └─ onboarding_local_datasource.dart
  │ │ └─ repositories/
  │ │   └─ onboarding_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ onboarding_progress.dart
  │ │ ├─ repositories/
  │ │ │ └─ onboarding_repository.dart
  │ │ └─ usecases/
  │ │   ├─ get_onboarding_progress.dart
  │ │   ├─ complete_step.dart
  │ │   └─ finish_onboarding.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ onboarding_state_provider.dart
  │   │ └─ onboarding_controller.dart
  │   ├─ pages/
  │   │ ├─ onboarding_start_page.dart
  │   │ ├─ onboarding_photo_page.dart
  │   │ ├─ onboarding_details_page.dart
  │   │ ├─ onboarding_interests_page.dart
  │   │ ├─ onboarding_location_page.dart
  │   │ └─ onboarding_done_page.dart
  │   └─ widgets/
  │     ├─ onboarding_stepper.dart
  │     └─ interest_chip.dart
  │
  ├─ profile/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ user_profile_model.dart
  │ │ │ └─ user_preferences_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ profile_firestore_datasource.dart
  │ │ │ └─ profile_storage_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ profile_mapper.dart
  │ │ └─ repositories/
  │ │   └─ profile_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ user_profile.dart
  │ │ │ └─ user_preferences.dart
  │ │ ├─ repositories/
  │ │ │ └─ profile_repository.dart
  │ │ └─ usecases/
  │ │   ├─ get_my_profile.dart
  │ │   ├─ get_user_profile.dart
  │ │   ├─ update_profile.dart
  │ │   ├─ upload_profile_photo.dart
  │ │   ├─ delete_profile_photo.dart
  │ │   └─ update_preferences.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ my_profile_provider.dart
  │   │ ├─ user_profile_provider.dart
  │   │ └─ profile_controller.dart
  │   ├─ pages/
  │   │ ├─ my_profile_page.dart
  │   │ ├─ edit_profile_page.dart
  │   │ ├─ user_profile_page.dart
  │   │ └─ preferences_page.dart
  │   └─ widgets/
  │     ├─ profile_header.dart
  │     ├─ profile_photo_grid.dart
  │     └─ edit_profile_form.dart
  │
  ├─ social_graph/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ follow_edge_model.dart
  │ │ ├─ datasources/
  │ │ │ └─ social_graph_firestore_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ social_graph_mapper.dart
  │ │ └─ repositories/
  │ │   └─ social_graph_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ follow_edge.dart
  │ │ ├─ repositories/
  │ │ │ └─ social_graph_repository.dart
  │ │ └─ usecases/
  │ │   ├─ follow_user.dart
  │ │   ├─ unfollow_user.dart
  │ │   ├─ list_followers.dart
  │ │   ├─ list_following.dart
  │ │   └─ is_following.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ followers_provider.dart
  │   │ ├─ following_provider.dart
  │   │ └─ social_graph_controller.dart
  │   ├─ pages/
  │   │ ├─ followers_page.dart
  │   │ └─ following_page.dart
  │   └─ widgets/
  │     └─ user_list_tile.dart
  │
  ├─ feed/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ feed_item_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ feed_firestore_datasource.dart
  │ │ │ └─ feed_functions_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ feed_mapper.dart
  │ │ └─ repositories/
  │ │   └─ feed_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ feed_item.dart
  │ │ ├─ repositories/
  │ │ │ └─ feed_repository.dart
  │ │ └─ usecases/
  │ │   ├─ get_home_feed.dart
  │ │   ├─ refresh_feed.dart
  │ │   └─ paginate_feed.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ home_feed_provider.dart
  │   │ └─ feed_controller.dart
  │   ├─ pages/
  │   │ └─ home_feed_page.dart
  │   └─ widgets/
  │     ├─ feed_list.dart
  │     └─ feed_skeleton.dart
  │
  ├─ posts/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ post_model.dart
  │ │ │ ├─ comment_model.dart
  │ │ │ └─ reaction_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ posts_firestore_datasource.dart
  │ │ │ ├─ comments_firestore_datasource.dart
  │ │ │ └─ posts_storage_datasource.dart
  │ │ ├─ mappers/
  │ │ │ ├─ post_mapper.dart
  │ │ │ └─ comment_mapper.dart
  │ │ └─ repositories/
  │ │   └─ posts_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ post.dart
  │ │ │ ├─ comment.dart
  │ │ │ └─ reaction.dart
  │ │ ├─ repositories/
  │ │ │ └─ posts_repository.dart
  │ │ └─ usecases/
  │ │   ├─ create_post.dart
  │ │   ├─ delete_post.dart
  │ │   ├─ get_post.dart
  │ │   ├─ list_user_posts.dart
  │ │   ├─ like_post.dart
  │ │   ├─ unlike_post.dart
  │ │   ├─ add_comment.dart
  │ │   ├─ delete_comment.dart
  │ │   └─ list_comments.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ post_provider.dart
  │   │ ├─ comments_provider.dart
  │   │ └─ posts_controller.dart
  │   ├─ pages/
  │   │ ├─ create_post_page.dart
  │   │ ├─ post_detail_page.dart
  │   │ └─ comments_page.dart
  │   └─ widgets/
  │     ├─ post_card.dart
  │     ├─ post_actions_bar.dart
  │     └─ comment_tile.dart
  │
  ├─ stories/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ story_model.dart
  │ │ │ └─ story_view_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ stories_firestore_datasource.dart
  │ │ │ └─ stories_storage_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ story_mapper.dart
  │ │ └─ repositories/
  │ │   └─ stories_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ story.dart
  │ │ │ └─ story_view.dart
  │ │ ├─ repositories/
  │ │ │ └─ stories_repository.dart
  │ │ └─ usecases/
  │ │   ├─ create_story.dart
  │ │   ├─ list_stories.dart
  │ │   ├─ mark_story_viewed.dart
  │ │   ├─ list_story_viewers.dart
  │ │   └─ delete_story.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ stories_provider.dart
  │   │ └─ stories_controller.dart
  │   ├─ pages/
  │   │ ├─ stories_tray_page.dart
  │   │ ├─ story_viewer_page.dart
  │   │ └─ create_story_page.dart
  │   └─ widgets/
  │     ├─ story_bubble.dart
  │     ├─ story_progress_bar.dart
  │     └─ story_viewer_controls.dart
  │
  ├─ reels/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ reel_model.dart
  │ │ │ └─ reel_reaction_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ reels_firestore_datasource.dart
  │ │ │ └─ reels_storage_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ reel_mapper.dart
  │ │ └─ repositories/
  │ │   └─ reels_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ reel.dart
  │ │ │ └─ reel_reaction.dart
  │ │ ├─ repositories/
  │ │ │ └─ reels_repository.dart
  │ │ └─ usecases/
  │ │   ├─ create_reel.dart
  │ │   ├─ list_reels.dart
  │ │   ├─ like_reel.dart
  │ │   ├─ unlike_reel.dart
  │ │   └─ increment_watch_time.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ reels_feed_provider.dart
  │   │ └─ reels_controller.dart
  │   ├─ pages/
  │   │ ├─ reels_feed_page.dart
  │   │ └─ create_reel_page.dart
  │   └─ widgets/
  │     ├─ reel_player.dart
  │     └─ reel_actions.dart
  │
  ├─ discovery/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ discovery_profile_model.dart
  │ │ │ └─ discovery_filters_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ discovery_firestore_datasource.dart
  │ │ │ └─ discovery_functions_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ discovery_mapper.dart
  │ │ └─ repositories/
  │ │   └─ discovery_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ discovery_profile.dart
  │ │ │ └─ discovery_filters.dart
  │ │ ├─ repositories/
  │ │ │ └─ discovery_repository.dart
  │ │ └─ usecases/
  │ │   ├─ get_candidates.dart
  │ │   ├─ apply_filters.dart
  │ │   └─ prefetch_candidates.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ discovery_candidates_provider.dart
  │   │ └─ discovery_controller.dart
  │   ├─ pages/
  │   │ ├─ discovery_deck_page.dart
  │   │ └─ discovery_filters_page.dart
  │   └─ widgets/
  │     ├─ swipe_deck.dart
  │     ├─ profile_card.dart
  │     └─ swipe_buttons.dart
  │
  ├─ swipes/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ swipe_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ swipes_firestore_datasource.dart
  │ │ │ └─ swipes_functions_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ swipe_mapper.dart
  │ │ └─ repositories/
  │ │   └─ swipes_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ swipe.dart
  │ │ ├─ repositories/
  │ │ │ └─ swipes_repository.dart
  │ │ └─ usecases/
  │ │   ├─ send_swipe.dart
  │ │   ├─ undo_swipe.dart
  │ │   └─ get_swipe_limits.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ └─ swipes_controller.dart
  │   └─ widgets/
  │     └─ swipe_feedback_overlay.dart
  │
  ├─ matches/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ └─ match_model.dart
  │ │ ├─ datasources/
  │ │ │ └─ matches_firestore_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ match_mapper.dart
  │ │ └─ repositories/
  │ │   └─ matches_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ └─ match.dart
  │ │ ├─ repositories/
  │ │ │ └─ matches_repository.dart
  │ │ └─ usecases/
  │ │   ├─ observe_matches.dart
  │ │   ├─ list_matches.dart
  │ │   └─ unmatch.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ matches_provider.dart
  │   │ └─ matches_controller.dart
  │   ├─ pages/
  │   │ └─ matches_page.dart
  │   └─ widgets/
  │     └─ match_tile.dart
  │
  ├─ chat/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ chat_thread_model.dart
  │ │ │ └─ chat_message_model.dart
  │ │ ├─ datasources/
  │ │ │ └─ chat_firestore_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ chat_mapper.dart
  │ │ └─ repositories/
  │ │   └─ chat_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ chat_thread.dart
  │ │ │ └─ chat_message.dart
  │ │ ├─ repositories/
  │ │ │ └─ chat_repository.dart
  │ │ └─ usecases/
  │ │   ├─ observe_threads.dart
  │ │   ├─ observe_messages.dart
  │ │   ├─ send_message.dart
  │ │   ├─ mark_read.dart
  │ │   └─ delete_message.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ threads_provider.dart
  │   │ ├─ messages_provider.dart
  │   │ └─ chat_controller.dart
  │   ├─ pages/
  │   │ ├─ chat_threads_page.dart
  │   │ └─ chat_room_page.dart
  │   └─ widgets/
  │     ├─ message_bubble.dart
  │     ├─ message_input.dart
  │     └─ typing_indicator.dart
  │
  ├─ notifications/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ app_notification_model.dart
  │ │ │ └─ fcm_token_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ notifications_firestore_datasource.dart
  │ │ │ └─ fcm_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ notifications_mapper.dart
  │ │ └─ repositories/
  │ │   └─ notifications_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ app_notification.dart
  │ │ │ └─ fcm_token.dart
  │ │ ├─ repositories/
  │ │ │ └─ notifications_repository.dart
  │ │ └─ usecases/
  │ │   ├─ observe_notifications.dart
  │ │   ├─ mark_notification_seen.dart
  │ │   ├─ register_fcm_token.dart
  │ │   └─ unregister_fcm_token.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ ├─ notifications_provider.dart
  │   │ └─ notifications_controller.dart
  │   ├─ pages/
  │   │ └─ notifications_page.dart
  │   └─ widgets/
  │     └─ notification_tile.dart
  │
  ├─ moderation/
  │ ├─ data/
  │ │ ├─ models/
  │ │ │ ├─ report_model.dart
  │ │ │ └─ blocked_user_model.dart
  │ │ ├─ datasources/
  │ │ │ ├─ moderation_firestore_datasource.dart
  │ │ │ └─ moderation_functions_datasource.dart
  │ │ ├─ mappers/
  │ │ │ └─ moderation_mapper.dart
  │ │ └─ repositories/
  │ │   └─ moderation_repository_impl.dart
  │ ├─ domain/
  │ │ ├─ entities/
  │ │ │ ├─ report.dart
  │ │ │ └─ blocked_user.dart
  │ │ ├─ repositories/
  │ │ │ └─ moderation_repository.dart
  │ │ └─ usecases/
  │ │   ├─ report_user.dart
  │ │   ├─ report_post.dart
  │ │   ├─ block_user.dart
  │ │   ├─ unblock_user.dart
  │ │   └─ list_blocked_users.dart
  │ └─ presentation/
  │   ├─ providers/
  │   │ └─ moderation_controller.dart
  │   ├─ pages/
  │   │ ├─ report_page.dart
  │   │ └─ blocked_users_page.dart
  │   └─ widgets/
  │     └─ report_reason_selector.dart
  │
  └─ settings/
    ├─ data/
    │ ├─ models/
    │ │ └─ settings_model.dart
    │ ├─ datasources/
    │ │ ├─ settings_firestore_datasource.dart
    │ │ └─ settings_local_datasource.dart
    │ ├─ mappers/
    │ │ └─ settings_mapper.dart
    │ └─ repositories/
    │   └─ settings_repository_impl.dart
    ├─ domain/
    │ ├─ entities/
    │ │ └─ settings.dart
    │ ├─ repositories/
    │ │ └─ settings_repository.dart
    │ └─ usecases/
    │   ├─ get_settings.dart
    │   ├─ update_settings.dart
    │   ├─ delete_account.dart
    │   └─ sign_out_from_settings.dart
    └─ presentation/
      ├─ providers/
      │ ├─ settings_provider.dart
      │ └─ settings_controller.dart
      ├─ pages/
      │ ├─ settings_page.dart
      │ ├─ privacy_settings_page.dart
      │ └─ account_settings_page.dart
      └─ widgets/
        ├─ settings_section.dart
        └─ settings_tile.dart
