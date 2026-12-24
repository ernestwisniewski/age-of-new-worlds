SHELL := /bin/sh
.DEFAULT_GOAL := help

ifneq ($(wildcard $(CURDIR)/.toolchains/cargo/bin/rustup),)
export RUSTUP_HOME := $(CURDIR)/.toolchains/rustup
export CARGO_HOME := $(CURDIR)/.toolchains/cargo
export PATH := $(CARGO_HOME)/bin:$(PATH)
endif
ifneq ($(wildcard $(CURDIR)/.toolchains/flutter/bin/flutter),)
export PATH := $(CURDIR)/.toolchains/flutter/bin:$(PATH)
export PUB_CACHE ?= $(CURDIR)/.toolchains/pub-cache
build-web run-web test-web test-start test-reference-start test-reference-matches test-m2-visuals test-reference-m2 test-start-online flutter-client-check server-integration-test: export HOME := $(CURDIR)/.toolchains/home
# Resolve Docker's selected context before changing HOME for the Dart hooks.
LOCAL_DOCKER_CONFIG := $(if $(DOCKER_CONFIG),$(DOCKER_CONFIG),$(HOME)/.docker)
server-integration-test test-start-online: export DOCKER_CONFIG := $(LOCAL_DOCKER_CONFIG)
endif

LOCAL_FLUTTER_BIN := $(CURDIR)/.fvm/flutter_sdk/bin
ifneq ($(wildcard $(LOCAL_FLUTTER_BIN)/flutter),)
export PATH := $(LOCAL_FLUTTER_BIN):$(PATH)
endif

CARGO ?= cargo
DART ?= dart
FLUTTER ?= flutter
SERVERPOD_CLI ?= $(DART) pub global run serverpod_cli:serverpod_cli --no-analytics
COMPOSE ?= docker compose
RUST_WORKSPACE ?= engine
FLUTTER_CLIENT ?= clients/aonw_flutter
GODOT_PROJECT ?= clients/aonw_godot
GODOT_PINNED_VERSION := $(strip $(shell cat .godot-version 2>/dev/null))
GODOT_BIN ?= $(if $(wildcard /Applications/Godot.app/Contents/MacOS/Godot),/Applications/Godot.app/Contents/MacOS/Godot,godot)
FLUTTER_CLIENT_DEVICE ?= macos
WEB_PORT ?= 7357
WEB_TEST_FLAGS ?=
WEB_CARGO_DIR := $(CURDIR)/build/web-cargo
WEB_ENGINE := $(WEB_CARGO_DIR)/wasm32-unknown-unknown/release/aonw_flutter.wasm
LOCAL_API_BASE_URL ?= http://127.0.0.1:8080
FLUTTER_CLIENT_API_BASE_URL ?= https://api.aonw.net
FLUTTER_CLIENT_BUILD_NUMBER ?= 1
FLUTTER_CLIENT_RELEASE_APP ?= $(FLUTTER_CLIENT)/build/macos/Build/Products/Release/aonw_flutter.app
SERVER_ENV_FILE ?= $(CURDIR)/.env
PROFILE ?= dev
HEALTH_URL ?= https://api.aonw.net/readyz
ARCHITECTURE_SNAPSHOT_PATH ?= /tmp/aonw-architecture-baseline.json
ENGINE_RUNTIME_PERFORMANCE_REPORT_PATH ?= /tmp/aonw-engine-runtime-performance.json
ENGINE_PERFORMANCE_REPORT_PATH ?= /tmp/aonw-engine-performance.json
ENGINE_PERFORMANCE_SNAPSHOT_PATH ?= /tmp/aonw-engine-performance-baseline.json
COMPOSE_BASE_FILES = -f compose.yml
COMPOSE_STAGING_FILES = $(COMPOSE_BASE_FILES) -f compose.staging.yml
COMPOSE_PROD_FILES = $(COMPOSE_BASE_FILES) -f compose.prod.yml
COMPOSE_PROFILE_FILES = $(if $(filter staging,$(PROFILE)),$(COMPOSE_STAGING_FILES),$(if $(filter prod,$(PROFILE)),$(COMPOSE_PROD_FILES),$(COMPOSE_BASE_FILES)))
COMPOSE_PROFILE = $(COMPOSE) $(COMPOSE_PROFILE_FILES) --profile "$(PROFILE)"

.PHONY: \
	help toolchain-check bootstrap dependencies \
	bootstrap-start test-start test-start-online test-reference-start test-reference-matches test-full-matches test-starter-order test-start-rotation test-start-validation test-starter-openings test-capital-openings test-expansion-safety test-founder-protection test-settler-defense test-expansion-balance test-expansion-geography test-expansion-access test-expansion-scouting test-expansion-timing test-expansion-workers test-expansion-priorities test-expansion-reinforcements test-expansion-relief test-expansion-consolidation test-expansion-initiative test-expansion-exits test-expansion-departure test-expansion-routing test-settler-visibility test-m2-visuals test-reference-m2 start-assets-test flutter-release-config-check \
	web-setup engine-web-build build-web run-web test-web web-runner-test \
	flutter-client-dependencies flutter-client-format-check \
	flutter-client-analyze flutter-client-test flutter-client-map-contract-test \
	flutter-client-check flutter-client-coverage-report \
	flutter-client-device-test flutter-client-performance-check flutter-client-full-hud-performance-check \
	flutter-client-run flutter-client-release-build flutter-client-release-bundle-check flutter-client-release-check \
	client-dependency-check client-boundary-test dart-architecture-check \
	dart-architecture-snapshot architecture-check \
	engine-client-dependencies server-client-dependencies \
	server-native-dependencies server-dependencies \
	rust-format-check rust-clippy rust-test rust-test-release rust-doc \
	rust-release-compile-smoke rust-check engine-architecture-policy-check \
	engine-architecture-policy-test engine-architecture-check engine-check \
	engine-quality-check engine-client-test engine-runtime-performance-report \
	engine-runtime-performance-policy-test engine-runtime-performance-check \
	engine-performance-report engine-performance-policy-test engine-performance-check \
	engine-performance-snapshot engine-benchmark godot-check \
	server-client-analyze server-client-test server-native-analyze \
	server-native-test server-analyze server-test server-integration-test \
	dart-format-check format-check analyze check ci release-check \
	serverpod-version serverpod-cli-check serverpod-cli-install \
	serverpod-cli-ensure generated-code-check \
	profile-check compose-check docker-context-check docker-build serverpod-ops-check \
	serverpod-seed-test-users serverpod-runtime-smoke \
	up health local local-start local-up local-health local-multiplayer-smoke local-down

# Keep bootstrap caches and Flutter settings local to this checkout.
bootstrap-start: export HOME := $(CURDIR)/.toolchains/home
bootstrap-start:
	@mkdir -p "$(HOME)"
	@tool/bootstrap_start_macos.sh
	@$(MAKE) test-start

start-assets-test:
	@python3 -B tool/test_start_assets.py

test-reference-start: toolchain-check
	@python3 -B tool/check_reference_maps.py
	@tool/test_reference_start.sh

test-full-matches:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start full_matches -- --ignored --nocapture --test-threads=4

test-starter-order:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::paired_turn_order -- --exact --ignored --nocapture

test-start-rotation:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::rotated_duels -- --exact --ignored --nocapture

test-start-validation:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::validation_duels -- --exact --ignored --nocapture

test-starter-openings:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::starter_openings -- --exact --ignored --nocapture

test-capital-openings:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::capital_openings -- --exact --ignored --nocapture

test-expansion-safety:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::expansion_safety -- --exact --ignored --nocapture

test-founder-protection:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::founder_protection -- --exact --ignored --nocapture

test-settler-defense:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::settler_defense -- --exact --ignored --nocapture

test-expansion-balance:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::expansion_balance -- --exact --ignored --nocapture

test-expansion-geography:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start geography::compare_discovery -- --exact --ignored --nocapture

test-expansion-workers:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start workers::compare_workers -- --exact --ignored --nocapture

test-expansion-priorities:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start priorities::compare_priorities -- --exact --ignored --nocapture

test-expansion-reinforcements:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start reinforcements::compare_reinforcements -- --exact --ignored --nocapture

test-expansion-relief:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start relief::compare_relief -- --exact --ignored --nocapture

test-expansion-consolidation:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start consolidation::compare_consolidation -- --exact --ignored --nocapture

test-expansion-initiative:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start initiative::compare_initiative -- --exact --ignored --nocapture

test-expansion-exits:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start exits::compare_exits -- --exact --ignored --nocapture

test-expansion-departure:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::expansion_departure -- --exact --ignored --nocapture

test-expansion-routing:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start starter_order::routing::compare_routing -- --exact --ignored --nocapture

test-expansion-timing:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start geography::timing::compare_timing -- --exact --ignored --nocapture

test-expansion-scouting:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start scouting::compare_scouting -- --exact --ignored --nocapture

test-expansion-access:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start geography::access::compare_openings -- --exact --ignored --nocapture
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start geography::access::confirm_starter_access -- --exact --ignored --nocapture

test-settler-visibility:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release -p aonw_ai --test packaged_ai_start settler_visibility::compare_discovery -- --exact --ignored --nocapture

REFERENCE_SEEDS ?= 1001 1002 1003 1004 1005
test-reference-matches:
	@tool/test_reference_start.sh --full-matches $(REFERENCE_SEEDS)

test-m2-visuals: toolchain-check
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) pub get --enforce-lockfile $(PUB_GET_FLAGS)
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub \
		test/features/map/infrastructure/native_reference_maps_test.dart \
		test/features/map/infrastructure/native_map_zoom_test.dart \
		test/features/map/infrastructure/native_map_move_test.dart \
		test/features/map/infrastructure/player_map_view_mapper_test.dart \
		test/features/production/presentation/production_change_dialog_test.dart \
		test/features/map/presentation/widgets/map_production_change_test.dart \
		test/features/cities/infrastructure/native_city_smoke_test.dart \
		test/features/combat/presentation/ \
		test/features/map/presentation/widgets/map_attack_toolbar_test.dart \
		test/features/map/presentation/widgets/map_attack_toolbar_golden_test.dart \
		test/features/resources/presentation/ \
		test/features/objectives/presentation/active_objectives_test.dart \
		test/features/players/presentation/ \
		test/features/onboarding/presentation/map_hint_menu_test.dart \
		test/design_system/widgets/aonw_hud_rail_test.dart \
		test/features/map/presentation/widgets/map_menu_button_test.dart \
		test/features/map/presentation/widgets/map_quick_options_test.dart \
		test/game/city_territory_layer_test.dart \
		test/game/tile_marker_stack_test.dart \
		test/game/city_sprite_mip_cache_test.dart \
		test/game/map_sprite_shadow_cache_test.dart \
		test/game/unit_marker_position_test.dart \
		test/game/map_territory_glow_cache_test.dart \
		test/features/map/presentation/widgets/map_hud_landscape_test.dart \
		test/features/map/presentation/widgets/map_selection_gameplay_test.dart \
		test/features/research/infrastructure/native_research_smoke_test.dart \
		test/game/map_interaction_layers_test.dart test/game/map_era_tint_layer_test.dart \
		test/game/map_era_tint_culling_test.dart \
		test/features/map/presentation/map_render_snapshot_test.dart \
		test/game/map_tile_details_layer_test.dart test/game/unit_map_layer_test.dart \
		test/features/objectives/presentation/victory_guidance_test.dart \
		test/game/static_map_layers_test.dart test/game/map_terrain_culling_test.dart \
		test/features/map/application/map_unit_tap_test.dart \
		test/features/map/presentation/widgets/map_screen_move_tap_test.dart \
		test/game/map_action_palette_layer_test.dart \
		test/features/map/application/map_move_targeting_test.dart \
		test/game/map_route_timing_test.dart test/game/map_stored_route_test.dart \
		test/game/map_route_animation_test.dart test/game/map_route_animation_golden_test.dart \
		test/game/map_path_regions_test.dart test/game/map_territory_culling_test.dart \
		test/features/cities/presentation/city_artifacts_panel_test.dart \
		test/game/city_health_bar_test.dart test/game/city_capital_marker_test.dart \
		test/features/map/presentation/widgets/flame_static_map_golden_test.dart \
		test/features/map/presentation/widgets/map_city_label_input_test.dart \
		test/features/research/presentation/ \
		test/features/diplomacy/presentation/ \
		test/features/objectives/presentation/match_outcome_overlay_test.dart \
		test/app/navigation/aonw_router_outcome_test.dart \
		test/features/map/presentation/widgets/map_hud_chrome_test.dart \
		test/features/map/presentation/widgets/map_hud_gamepad_test.dart \
		test/features/map/presentation/widgets/map_active_order_toolbar_golden_test.dart \
		test/features/artifacts/presentation/artifact_glyph_test.dart \
		test/game/artifact_marker_parity_test.dart test/game/objective_marker_parity_test.dart \
		test/game/map_marker_parity_test.dart test/game/city_marker_label_test.dart \
		test/game/map_badge_animation_test.dart test/game/map_selection_pulse_test.dart \
		test/game/map_fog_shader_test.dart test/game/map_inspection_animation_test.dart \
		test/game/map_combat_camera_test.dart test/game/map_combat_feedback_test.dart \
		test/game/map_combat_layers_test.dart test/game/map_unit_march_test.dart

test-reference-m2: test-m2-visuals
	@python3 -B tool/check_reference_maps.py
	@FLUTTER="$(FLUTTER)" bash tool/reference/check_m2_visuals.sh $(PUB_GET_FLAGS)
	@FLUTTER="$(FLUTTER)" bash tool/reference/check_m2_board.sh $(PUB_GET_FLAGS)
	@FLUTTER="$(FLUTTER)" bash tool/reference/check_m2_hud.sh $(PUB_GET_FLAGS)

test-start-online: toolchain-check dependencies
	@DART="$(DART)" FLUTTER="$(FLUTTER)" COMPOSE="$(COMPOSE)" tool/run_server_integration.sh public-client

test-start: start-assets-test toolchain-check
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked -p aonw_content -p aonw_domain -p aonw_engine -p aonw_ai -p aonw_local_runtime -p aonw_server_runtime
	@$(MAKE) engine-client-dependencies flutter-client-dependencies
	@cd packages/aonw_engine_client && $(DART) test test/protocol_match_test.dart test/protocol_player_fog_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub \
		test/features/local_game test/features/multiplayer test/app/navigation \
		test/features/replay test/features/settings \
		test/features/map/infrastructure/native_reference_maps_test.dart \
		test/features/map/infrastructure/recipient_projection_cache_test.dart \
		test/game/map_marker_parity_test.dart test/game/city_marker_label_test.dart \
		test/game/map_tile_details_layer_test.dart \
		test/features/map/application/map_coordinator_roster_test.dart \
		test/features/map/application/map_coordinator_network_test.dart

help:
	@echo "AoNW development targets"
	@echo "  make bootstrap-start           Install pinned SDKs (Apple Silicon) and run opening tests"
	@echo "  make test-start                Test packaged openings with installed SDKs"
	@echo "  make test-start-online         Test SDK and Flutter against isolated PostgreSQL and Serverpod"
	@echo "  make test-m2-visuals           Test map markers, HUD, animation and dialogs"
	@echo "  make test-reference-m2         Check M2 visuals against the pinned archive"
	@echo "  make test-reference-start      Test the pinned archive in a temporary directory"
	@echo "  make test-full-matches         Run 25 Rust matches with save and replay verification"
	@echo "  make test-starter-order        Compare both AI planning orders in 40 Starter pairs"
	@echo "  make test-start-rotation       Rotate countries, starts and AI order on Starter and Dravonia"
	@echo "  make test-starter-openings     Compare combat and city founding in 160 Starter pairs"
	@echo "  make test-capital-openings     Compare worker and settler timing in 160 Starter duels"
	@echo "  make test-expansion-safety     Trace settler stops and founding orders in 320 Starter duels"
	@echo "  make test-founder-protection   Check pending founding orders in 160 fresh Starter duels"
	@echo "  make test-settler-defense      Compare planning order and recruit losses in 320 Starter duels"
	@echo "  make test-expansion-balance    Trace the approach to a third city in 160 Starter duels"
	@echo "  make test-expansion-geography  Compare discovery after both second cities on 40 Starter worlds"
	@echo "  make test-expansion-workers Compare worker production and improvements in 320 Starter duels"
	@echo "  make test-expansion-priorities Compare city defense and civilian losses in 320 Starter duels"
	@echo "  make test-expansion-reinforcements Compare reserve routes in 320 Starter duels"
	@echo "  make test-expansion-relief     Compare damaged city defenses in 320 Starter duels"
	@echo "  make test-expansion-consolidation Follow the third city and earlier defenses in 320 Starter duels"
	@echo "  make test-expansion-initiative Trace cover and the first orders after deployment in 320 Starter duels"
	@echo "  make test-expansion-exits      Compare settler exits before and after allied moves in 320 Starter duels"
	@echo "  make test-expansion-departure  Track the first two turns of new settlers in 320 Starter duels"
	@echo "  make test-expansion-routing    Trace settler returns and third city routes in 320 Starter duels"
	@echo "  make test-expansion-timing     Measure third city travel and waits in 320 Starter duels"
	@echo "  make test-expansion-scouting   Trace first expansion discoveries in 320 Starter duels"
	@echo "  make test-expansion-access     Check border access in 360 Starter and Dravonia duels"
	@echo "  make test-settler-visibility   Compare local and full-map discovery in 140 Starter duels"
	@echo "  make test-start-validation     Check both positions and AI orders on ten fresh seeds per map"
	@echo "  make test-reference-matches    Simulate both turn modes in the pinned Dart archive"
	@echo "  make bootstrap                 Install locked dependencies and Serverpod CLI"
	@echo "  make engine-quality-check      Run the engine quality gate"
	@echo "  make engine-performance-check  Verify portable engine work budgets"
	@echo "  make engine-runtime-performance-policy-test Check runtime budgets against the portable baseline"
	@echo "  make engine-runtime-performance-report Diagnose runtime limits on this host"
	@echo "  make engine-runtime-performance-check Verify pinned runtime budgets"
	@echo "  make web-setup                 Install the Wasm target for the pinned Rust toolchain"
	@echo "  make build-web                 Build the Flutter client and Rust worker into build/web"
	@echo "  make run-web                   Serve local play on http://127.0.0.1:$(WEB_PORT)"
	@echo "  make test-web                  Check the Rust worker and both Flutter targets in Chrome"
	@echo "  make test-web WEB_TEST_FLAGS=--manual   Open both printed test URLs in your browser"
	@echo "  make test-web WEB_TEST_FLAGS='--browser safari'   Test the default loader in Safari, Firefox or Chrome"
	@echo "  make test-web WEB_TEST_FLAGS='--browser ios-safari --profile-map'   Profile in iPhone Simulator"
	@echo "  make web-runner-test           Check the browser runner without Chrome or Flutter"
	@echo "  make flutter-client-check      Format, analyze, and test the Flutter client"
	@echo "  make flutter-client-release-bundle-check   Verify a local macOS app and its Rust engine"
	@echo "  make architecture-check        Verify Dart, client, and engine architecture budgets"
	@echo "  make server-test               Analyze and test the Serverpod host"
	@echo "  make ci                        Run the repository CI gate"
	@echo "  make local-start               Build and start the local Serverpod stack"
	@echo "  make local                     Start the stack and run the Flutter client"
	@echo "  make local-down                Stop the local stack"
	@echo "  make server-init PROFILE=prod DOMAIN=aonw.net   Initialize a fresh VPS"
	@echo "  make deploy-preflight PROFILE=prod              Check VPS configuration"
	@echo "  make deploy PROFILE=prod       Pull, build and verify on the VPS (MIGRATE=1 for schema changes)"
	@echo "  make deploy-server PROFILE=prod Run the VPS deploy over SSH"
	@echo "  make build-sites               Stage the homepage and engine docs locally"
	@echo "  make deploy-sites              Build and upload both sites (DRY_RUN=1 previews SSH)"
	@echo "  make deploy-homepage           Build and upload only the homepage"
	@echo "  make health-sites              Verify the public sites and statistics API"
	@echo "  make deploy-test               Run offline deployment tests"

toolchain-check:
	@command -v git >/dev/null || { echo "git is required."; exit 1; }
	@command -v $(CARGO) >/dev/null || { echo "cargo is required."; exit 1; }
	@command -v rustc >/dev/null || { echo "rustc is required."; exit 1; }
	@command -v $(DART) >/dev/null || { echo "dart is required."; exit 1; }
	@command -v $(FLUTTER) >/dev/null || { echo "flutter is required."; exit 1; }
	@required_flutter=$$(sed -n 's/.*"flutter"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' .fvmrc); \
		actual_flutter=$$($(FLUTTER) --version | awk '$$1 == "Flutter" { print $$2; exit }'); \
		test -n "$$required_flutter" && test "$$actual_flutter" = "$$required_flutter" || { \
			echo "Flutter $$required_flutter is required; found $${actual_flutter:-unknown}."; exit 1; \
		}
	@required_rust=$$(awk -F '"' '/^channel = / { print $$2; exit }' $(RUST_WORKSPACE)/rust-toolchain.toml); \
		actual_rust=$$(rustc --version | awk '{ print $$2 }'); \
		test "$$actual_rust" = "$$required_rust" || { \
			echo "Rust $$required_rust is required; found $$actual_rust."; exit 1; \
		}

bootstrap: toolchain-check dependencies serverpod-cli-ensure
	@cd $(RUST_WORKSPACE) && $(CARGO) fetch --locked

dependencies: flutter-client-dependencies engine-client-dependencies server-client-dependencies server-native-dependencies server-dependencies

flutter-client-dependencies:
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) pub get --enforce-lockfile

engine-client-dependencies:
	@cd packages/aonw_engine_client && $(DART) pub get --enforce-lockfile

server-client-dependencies:
	@cd packages/aonw_server_client && $(DART) pub get --enforce-lockfile

server-native-dependencies:
	@cd packages/aonw_server_native && $(DART) pub get --enforce-lockfile

server-dependencies:
	@cd server && $(DART) pub get --enforce-lockfile

flutter-client-format-check:
	@cd $(FLUTTER_CLIENT) && $(DART) format --output=none --set-exit-if-changed lib test integration_test test_live

flutter-client-analyze: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) analyze --no-pub --fatal-infos --fatal-warnings

flutter-client-test: flutter-client-analyze
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub

flutter-client-map-contract-test: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub test/features/map/presentation/geometry/odd_q_flat_top_geometry_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub test/tool/map_asset_bundle_compiler_test.dart
	@cd $(FLUTTER_CLIENT) && $(DART) --packages=.dart_tool/package_config.json ../../tool/assets/compile/packaged_map_bundles.dart check

client-dependency-check:
	@tool/check_client_dependencies.sh

client-boundary-test:
	@tool/test_client_boundaries.sh

dart-architecture-check: flutter-client-dependencies
	@$(DART) --packages=$(FLUTTER_CLIENT)/.dart_tool/package_config.json tool/check_architecture.dart check

dart-architecture-snapshot: flutter-client-dependencies
	@$(DART) --packages=$(FLUTTER_CLIENT)/.dart_tool/package_config.json tool/check_architecture.dart snapshot > "$(ARCHITECTURE_SNAPSHOT_PATH)"
	@echo "Wrote architecture baseline candidate to $(ARCHITECTURE_SNAPSHOT_PATH)"

flutter-client-check: flutter-client-format-check flutter-client-test flutter-client-map-contract-test client-boundary-test dart-architecture-check

flutter-client-coverage-report: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --coverage --no-pub

flutter-client-device-test: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub integration_test/inspect_map_native_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-dds --no-pub integration_test/game_audio_playback_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-dds --no-pub integration_test/window_mode_native_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-dds --no-pub integration_test/turn_automation_native_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-dds --no-pub integration_test/map_zoom_native_test.dart
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-dds --no-pub integration_test/replay_hud_native_test.dart

flutter-client-performance-check: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) drive --profile --no-pub --target integration_test/flame_gameplay_performance_test.dart --driver integration_test/support/performance_driver.dart -d $(FLUTTER_CLIENT_DEVICE)

flutter-client-full-hud-performance-check: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) drive --profile --no-pub --target integration_test/full_hud_performance_test.dart --driver integration_test/support/performance_driver.dart -d $(FLUTTER_CLIENT_DEVICE)

flutter-client-run: flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) run --no-pub -d $(FLUTTER_CLIENT_DEVICE) --dart-define=AONW_API_BASE_URL=$(LOCAL_API_BASE_URL)

web-setup:
	@cd $(RUST_WORKSPACE) && rustup target add wasm32-unknown-unknown

engine-web-build:
	@cd $(RUST_WORKSPACE) && CARGO_PROFILE_RELEASE_STRIP=symbols $(CARGO) build \
		--locked --release --lib -p aonw_flutter \
		--target wasm32-unknown-unknown --target-dir "$(WEB_CARGO_DIR)"

BUILD_FLUTTER_WEB = python3 -B tool/build_web.py --flutter "$(FLUTTER)" \
	--client "$(FLUTTER_CLIENT)" --engine "$(WEB_ENGINE)"

build-web: engine-web-build flutter-client-dependencies
	@$(BUILD_FLUTTER_WEB)

web-runner-test:
	@python3 -B tool/test_browser_runner.py

test-web: web-runner-test engine-web-build flutter-client-dependencies
	@$(BUILD_FLUTTER_WEB) --test
	@AONW_WEB_DIR=build/web-test node --test tests/web/*.test.mjs
	@python3 -B tool/test_web.py build/web-test $(WEB_TEST_FLAGS)

run-web: build-web
	@python3 -m http.server $(WEB_PORT) --bind 127.0.0.1 --directory build/web

flutter-release-config-check:
	@python3 tool/check_flutter_release.py "$(FLUTTER_CLIENT_API_BASE_URL)" "$(FLUTTER_CLIENT_BUILD_NUMBER)"

flutter-client-release-build: flutter-release-config-check flutter-client-dependencies
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) build macos --release --no-pub \
		--build-number="$(FLUTTER_CLIENT_BUILD_NUMBER)" \
		--dart-define=AONW_BUILD_NUMBER="$(FLUTTER_CLIENT_BUILD_NUMBER)" \
		--dart-define=AONW_API_BASE_URL="$(FLUTTER_CLIENT_API_BASE_URL)"

flutter-client-release-bundle-check:
	@python3 tool/check_macos_bundle.py "$(FLUTTER_CLIENT_RELEASE_APP)" --build-number "$(FLUTTER_CLIENT_BUILD_NUMBER)"

flutter-client-release-check: flutter-client-check flutter-client-device-test flutter-client-performance-check flutter-client-full-hud-performance-check flutter-client-release-build
	@$(MAKE) --no-print-directory flutter-client-release-bundle-check

rust-format-check:
	@cd $(RUST_WORKSPACE) && $(CARGO) fmt --all -- --check

rust-clippy:
	@cd $(RUST_WORKSPACE) && $(CARGO) clippy --locked --workspace --all-targets --all-features -- -D warnings

rust-test:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --workspace --all-features

rust-test-release:
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked --release --workspace --all-features

rust-doc:
	@cd $(RUST_WORKSPACE) && RUSTDOCFLAGS="-D warnings" $(CARGO) doc --locked --workspace --all-features --no-deps

rust-release-compile-smoke:
	@cd $(RUST_WORKSPACE) && $(CARGO) build --locked --release --all-features -p aonw_flutter -p aonw_godot -p aonw_server_native

rust-check: rust-format-check rust-clippy rust-test rust-doc rust-release-compile-smoke

engine-architecture-policy-check:
	@tool/check_engine_architecture.py

engine-architecture-policy-test:
	@tool/test_engine_architecture.py

engine-architecture-check: engine-architecture-policy-check engine-architecture-policy-test

engine-check: rust-check engine-architecture-check

engine-runtime-performance-policy-test:
	@tool/check_engine_runtime_performance.py validate-policy
	@tool/test_engine_runtime_performance.py

engine-runtime-performance-report:
	@tool/check_engine_runtime_performance.py report --report "$(ENGINE_RUNTIME_PERFORMANCE_REPORT_PATH)"

engine-runtime-performance-check: engine-runtime-performance-policy-test
	@tool/check_engine_runtime_performance.py check --report "$(ENGINE_RUNTIME_PERFORMANCE_REPORT_PATH)"

engine-performance-policy-test:
	@tool/test_engine_performance.py

engine-performance-report:
	@tool/check_engine_performance.py report --report "$(ENGINE_PERFORMANCE_REPORT_PATH)"

engine-performance-check: engine-performance-policy-test engine-runtime-performance-policy-test
	@tool/check_engine_performance.py check --report "$(ENGINE_PERFORMANCE_REPORT_PATH)"

engine-performance-snapshot:
	@tool/check_engine_performance.py snapshot --report "$(ENGINE_PERFORMANCE_REPORT_PATH)" --snapshot "$(ENGINE_PERFORMANCE_SNAPSHOT_PATH)"

engine-benchmark:
	@cd $(RUST_WORKSPACE) && $(CARGO) bench --locked -p aonw_engine --bench movement
	@cd $(RUST_WORKSPACE) && $(CARGO) bench --locked -p aonw_local_runtime --bench runtime
	@cd $(RUST_WORKSPACE) && $(CARGO) bench --locked -p aonw_ai --bench planner

engine-quality-check: engine-check engine-client-test engine-performance-check

engine-client-test: engine-client-dependencies flutter-client-dependencies
	@cd packages/aonw_engine_client && $(DART) test
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) test --no-pub test/features/map/infrastructure/native_large_map_smoke_test.dart test/features/map/infrastructure/native_hex_inspection_smoke_test.dart test/features/map/infrastructure/native_turn_actions_smoke_test.dart

godot-check:
	@command -v "$(GODOT_BIN)" >/dev/null || { echo "Godot is required."; exit 1; }
	@actual=$$("$(GODOT_BIN)" --version | head -n 1); \
		test "$$actual" = "$(GODOT_PINNED_VERSION)" || { \
			echo "Godot $(GODOT_PINNED_VERSION) is required; found $${actual:-unknown}."; exit 1; \
		}
	@cd $(RUST_WORKSPACE) && $(CARGO) test --locked -p aonw_godot
	@tool/check_godot_runtime_assets.py
	@"$(GODOT_BIN)" --headless --path $(GODOT_PROJECT) --script res://tests/test_map_pipeline.gd
	@"$(GODOT_BIN)" --headless --path $(GODOT_PROJECT) --script res://tests/test_runtime.gd

server-client-analyze: server-client-dependencies
	@cd packages/aonw_server_client && $(DART) analyze --fatal-infos --fatal-warnings

server-client-test: server-client-analyze
	@cd packages/aonw_server_client && $(DART) test

server-native-analyze: server-native-dependencies
	@cd packages/aonw_server_native && $(DART) analyze --fatal-infos --fatal-warnings

server-native-test: server-native-analyze
	@cd packages/aonw_server_native && $(DART) test

server-analyze: server-dependencies
	@cd server && $(DART) analyze --fatal-infos --fatal-warnings

server-test: server-analyze
	@cd server && $(DART) test --exclude-tags integration

server-integration-test: server-dependencies
	@DART="$(DART)" COMPOSE="$(COMPOSE)" tool/run_server_integration.sh

dart-format-check:
	@files=$$(git ls-files --cached --others --exclude-standard -- '*.dart' \
		':(exclude)server/lib/src/generated/**' \
		':(exclude)server/test/integration/test_tools/**' \
		':(exclude)packages/aonw_server_client/lib/src/protocol/**' \
		| while IFS= read -r file; do test ! -f "$$file" || printf '%s\n' "$$file"; done); \
		test -n "$$files" || { echo "No tracked Dart files found."; exit 1; }; \
		$(DART) format --output=none --set-exit-if-changed $$files

architecture-check: client-boundary-test dart-architecture-check engine-architecture-check

format-check: dart-format-check rust-format-check

analyze: rust-clippy flutter-client-analyze server-client-analyze server-native-analyze server-analyze

check: rust-test flutter-client-test server-client-test server-native-test server-test

ci: start-assets-test deploy-test web-runner-test format-check engine-quality-check generated-code-check flutter-client-check server-client-test server-native-test server-test compose-check

release-check: ci rust-test-release engine-runtime-performance-check flutter-client-release-check serverpod-ops-check

serverpod-version:
	@version=$$(awk '/^dependencies:[[:space:]]*$$/ { found = 1; next } found && /^[^[:space:]#]/ { exit } found && $$1 == "serverpod:" && NF == 2 { print $$2; exit }' server/pubspec.yaml); \
		test -n "$$version" || { echo "Could not read the Serverpod version."; exit 1; }; \
		printf '%s\n' "$$version"

serverpod-cli-check:
	@expected=$$($(MAKE) --no-print-directory serverpod-version); \
		actual=$$($(SERVERPOD_CLI) --version 2>&1 | sed -n 's/^Serverpod version:[[:space:]]*//p' | head -n 1); \
		test "$$actual" = "$$expected" || { \
			echo "Serverpod CLI $$expected is required; found $${actual:-unknown}."; exit 1; \
		}

serverpod-cli-install:
	@version=$$($(MAKE) --no-print-directory serverpod-version); \
		$(DART) pub global activate serverpod_cli "$$version"
	@$(MAKE) --no-print-directory serverpod-cli-check

serverpod-cli-ensure:
	@if $(MAKE) --no-print-directory serverpod-cli-check >/dev/null 2>&1; then \
		echo "Serverpod CLI already matches $$($(MAKE) --no-print-directory serverpod-version)."; \
	else \
		$(MAKE) --no-print-directory serverpod-cli-install; \
	fi

generated-code-check: serverpod-cli-check
	@SERVERPOD_CLI="$(SERVERPOD_CLI)" tool/check_generated_code.sh

compose-check:
	@command -v docker >/dev/null || { echo "docker is required."; exit 1; }
	@$(COMPOSE) version >/dev/null
	@COMPOSE="$(COMPOSE)" tool/check_compose_run_modes.sh
	@set -a; . ./.env.example; set +a; $(COMPOSE) -f compose.yml config >/dev/null

profile-check:
	@case "$(PROFILE)" in \
		dev|tunnel|staging|prod) ;; \
		*) echo "PROFILE must be dev, tunnel, staging, or prod."; exit 1 ;; \
	 esac

docker-context-check:
	@command -v docker >/dev/null || { echo "docker is required."; exit 1; }
	@docker buildx build --check --file server/Dockerfile .

docker-build:
	@docker build --file server/Dockerfile --tag aonw-server:local .

serverpod-ops-check: generated-code-check compose-check docker-context-check

serverpod-seed-test-users: server-client-dependencies
	@set -a; \
		test -f "$(SERVER_ENV_FILE)" && . "$(SERVER_ENV_FILE)"; \
		set +a; \
		test -n "$${AONW_SEED_PASSWORD:-}" || { echo "AONW_SEED_PASSWORD is required."; exit 1; }; \
		cd packages/aonw_server_client && $(DART) run tool/seed_test_users.dart --host $(LOCAL_API_BASE_URL)/ --password "$$AONW_SEED_PASSWORD" --email-domain "$${AONW_SEED_EMAIL_DOMAIN:-example.test}"

serverpod-runtime-smoke: server-client-dependencies
	@cd packages/aonw_server_client && $(DART) run tool/critical_e2e.dart --host $(LOCAL_API_BASE_URL)/

local: local-start
	@cd $(FLUTTER_CLIENT) && $(FLUTTER) run --no-pub -d $(FLUTTER_CLIENT_DEVICE) --dart-define=AONW_API_BASE_URL=$(LOCAL_API_BASE_URL)

local-start: local-up serverpod-seed-test-users

local-up:
	@test -f "$(SERVER_ENV_FILE)" || { echo "Missing $(SERVER_ENV_FILE). Copy .env.example and replace its placeholder secrets."; exit 1; }
	@$(MAKE) --no-print-directory up PROFILE=dev
	@$(MAKE) --no-print-directory local-health

up: profile-check
	@$(COMPOSE_PROFILE) up -d --build --remove-orphans

health: profile-check
	@code=$$(curl -fsS --max-time 5 --retry 5 --retry-connrefused --retry-delay 2 \
		-o /dev/null -w '%{http_code}' "$(HEALTH_URL)") && test "$$code" = 200 || \
		{ echo "Readiness check failed (HTTP $$code)"; exit 1; }

.PHONY: server-init deploy-preflight deploy deploy-clean deploy-current status logs \
	deploy-server build-sites build-homepage build-engine-docs \
	deploy-sites deploy-homepage deploy-engine-docs deploy-sites-files \
	deploy-homepage-files deploy-engine-docs-files deploy-web-files deploy-download-files \
	health-sites health-homepage health-architecture health-stats health-engine-docs health-web deploy-test

# These commands run inside the server checkout. Read the updated Makefile
# and deployment scripts after the fast-forward, even with parallel make.
server-init:
	@python3 -B tool/deploy_server.py init

deploy-preflight:
	@python3 -B tool/deploy_server.py check

deploy deploy-clean: deploy-preflight
	@python3 -B tool/deploy_server.py pull
	@$(MAKE) --no-print-directory deploy-current CLEAN_BUILD=$(if $(filter deploy-clean,$@),1,0)

deploy-current:
	@python3 -B tool/deploy_server.py $(if $(filter 1,$(CLEAN_BUILD)),clean,release)

status: profile-check
	@$(COMPOSE_PROFILE) ps

logs: profile-check
	@$(COMPOSE_PROFILE) logs -f --tail=120 server

# Workstation commands. A -files target always uses the existing artifacts.
build-sites:
	@python3 -B tool/build_sites.py

build-homepage build-engine-docs:
	@python3 -B tool/build_sites.py --site $(@:build-%=%)

deploy-sites: build-sites
deploy-homepage: build-homepage
deploy-engine-docs: build-engine-docs
deploy-sites deploy-homepage deploy-engine-docs deploy-server:
	@python3 -B tool/deploy_remote.py $(@:deploy-%=%)

deploy-sites-files deploy-homepage-files deploy-engine-docs-files deploy-web-files:
	@python3 -B tool/deploy_remote.py $(@:deploy-%-files=%)

deploy-download-files:
	@python3 -B tool/deploy_remote.py downloads

health-sites health-homepage health-architecture health-stats health-engine-docs health-web:
	@python3 -B tool/check_sites.py $(@:health-%=%)

deploy-test:
	@python3 -B tool/test_build_sites.py
	@python3 -B tool/test_check_sites.py
	@python3 -B tool/test_deploy.py

local-health:
	@attempt=1; \
		while test $$attempt -le 30; do \
			if curl -fsS --max-time 3 $(LOCAL_API_BASE_URL)/livez; then exit 0; fi; \
			attempt=$$((attempt + 1)); sleep 2; \
		done; \
		echo "Server health check failed: $(LOCAL_API_BASE_URL)/livez"; exit 1

local-multiplayer-smoke: local-up serverpod-runtime-smoke

local-down:
	@$(COMPOSE) $(COMPOSE_BASE_FILES) --profile dev down --remove-orphans
