// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OTRA';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in to your account';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get loginGenericError => 'Unable to sign in. Please try again.';

  @override
  String tripDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidCredentials => 'Incorrect email address or password.';

  @override
  String get errorEmailNotConfirmed =>
      'Please confirm your email address before signing in.';

  @override
  String get errorEmailAlreadyRegistered =>
      'An account already exists with this email address.';

  @override
  String get errorWeakPassword => 'This password is too weak.';

  @override
  String get errorAuthRateLimited =>
      'Too many attempts. Try again in a moment.';

  @override
  String get errorAuthResponse =>
      'The sign-in response could not be processed.';

  @override
  String get errorAuthUnknown => 'A sign-in error occurred.';

  @override
  String get errorStaleRoute =>
      'The route changed in the meantime, please try again';

  @override
  String get errorInvalidRouteAnchor =>
      'This point is not on the selected section';

  @override
  String get errorInvalidRouteEdit => 'This route change is not possible';

  @override
  String get errorTripNotFound => 'This trip could not be found';

  @override
  String get errorRouteEdit => 'The route could not be changed';

  @override
  String get errorUsernameTaken => 'This name is already used by another user';

  @override
  String get errorUsernameInvalid => 'This name is not valid';

  @override
  String get errorProfileCreation => 'The account could not be created';

  @override
  String get errorProfileUpdate => 'The account could not be updated';

  @override
  String get errorAuthRequired => 'Sign-in required';

  @override
  String get errorUnreadableResponse =>
      'A server response could not be read. If the problem persists, update the app.';

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorInvalidServerResponse => 'Invalid server response';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorTripDeleted => 'This trip has been deleted';

  @override
  String get errorRouterUnavailable =>
      'The routing service is unavailable: your freehand line was kept';

  @override
  String get errorNoRouteFound =>
      'No route found for this line with this mode of travel: your freehand line was kept';

  @override
  String get errorEmptyRoute =>
      'The calculation returned no route: your freehand line was kept';

  @override
  String get errorRoutingUnknown =>
      'The route could not be calculated: your freehand line was kept';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get waypointDescriptionHint => 'Describe this waypoint...';

  @override
  String charactersCount(int count, int max) {
    return '$count / $max characters';
  }

  @override
  String errorOccurred(String error) {
    return 'An error occurred: $error';
  }

  @override
  String get datePick => 'Pick a date';

  @override
  String get dateClear => 'Clear the date';

  @override
  String get confirmDefaultMessage => 'Are you sure you want to do this?';

  @override
  String get confirmTitle => 'Warning';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonExplore => 'Explore';

  @override
  String get commonEdit => 'Edit';

  @override
  String get fieldRequired => 'This field cannot be empty';

  @override
  String charactersMax(int max) {
    return '$max characters maximum';
  }

  @override
  String get saveFailedRetry => 'Could not save, try again';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get displayNameHint => 'Your name';

  @override
  String get displayNameRequired => 'Please enter a name';

  @override
  String displayNameTooShort(int min) {
    return 'The name must be at least $min characters long';
  }

  @override
  String displayNameTooLong(int max) {
    return 'The name cannot exceed $max characters';
  }

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailRequired => 'Please enter your email address';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get stayRemoveTitle => 'Remove the end of stage?';

  @override
  String get stayRemoveMessage =>
      'The days of this stop disappear, along with the photos and notes they contain. The content of the legs moves to the following day.';

  @override
  String get commonRemove => 'Remove';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle => 'Create your account to get started';

  @override
  String get passwordRequiredNew => 'Please enter a password';

  @override
  String passwordTooShort(int min) {
    return 'The password must be at least $min characters long';
  }

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get passwordConfirmRequired => 'Please confirm your password';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get registerSubmit => 'Create my account';

  @override
  String get registerHaveAccount => 'I already have an account';

  @override
  String get errorRegister => 'An error occurred while creating the account.';

  @override
  String get registerSuccessTitle => 'Check your email';

  @override
  String get registerSuccessSubtitle => 'Your account has been created.';

  @override
  String get registerSuccessSentTo => 'We sent a confirmation email to:';

  @override
  String get registerSuccessInstructions =>
      'Click the link in this email to confirm your address and finish creating your account.';

  @override
  String get registerBackToLogin => 'Back to sign in';

  @override
  String get registerResendEmail => 'Resend the email';

  @override
  String get signInRequiredTitle => 'An account is required';

  @override
  String get signInRequiredFavorite =>
      'Sign in or create an account to add a trip to your favorites.';

  @override
  String get signInRequiredStartTrip =>
      'Sign in or create an account to start a trip.';

  @override
  String get signInRequiredAddToTrip =>
      'Sign in or create an account to add a place to a trip.';

  @override
  String get commonLater => 'Later';

  @override
  String get profilePictureEdit => 'Change photo';

  @override
  String get thumbnailError => 'Error';

  @override
  String get commonRetry => 'Retry';

  @override
  String get mobilityBike => 'Bike';

  @override
  String get mobilityCar => 'Car';

  @override
  String get mobilityBoat => 'Boat';

  @override
  String get mobilityWalk => 'Walking';

  @override
  String get mobilityTrain => 'Train';

  @override
  String get mobilityBus => 'Bus';

  @override
  String get mobilityUnknown => 'Not specified';

  @override
  String get waypointKindResupply => 'Resupply';

  @override
  String get waypointKindEat => 'Meal';

  @override
  String get waypointKindRepair => 'Repair';

  @override
  String get waypointKindSightsee => 'Sightseeing';

  @override
  String get waypointKindNone => 'None';

  @override
  String get waypointKindStay => 'Stop';

  @override
  String get tripStatusPlanned => 'Planned';

  @override
  String get tripStatusOngoing => 'Ongoing';

  @override
  String get tripStatusFinished => 'Finished';

  @override
  String get tripStatusLabel => 'Status';

  @override
  String get tripStatusNone => 'None';

  @override
  String get tripStatusTitle => 'Trip status';

  @override
  String get favoriteRemoveFailed =>
      'Could not remove this trip from your favorites.';

  @override
  String get favoriteAddFailed => 'Could not add this trip to your favorites.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get tripUntitled => 'Untitled trip';

  @override
  String tripDaysAndDistance(int days, String distance) {
    return '$days d · $distance';
  }

  @override
  String get searchUnavailable => 'Search unavailable.';

  @override
  String get searchNoResult => 'No results';

  @override
  String searchCategoryAroundYou(String category) {
    return '$category around you';
  }

  @override
  String get poiEau => 'Drinking water';

  @override
  String get poiCamping => 'Campsites';

  @override
  String get poiAbri => 'Huts and shelters';

  @override
  String get poiHebergement => 'Guesthouses and hotels';

  @override
  String get poiRavitaillement => 'Resupply';

  @override
  String get poiRestauration => 'Restaurants and cafés';

  @override
  String get poiVelo => 'Bike repair';

  @override
  String get poiToilettes => 'Toilets and showers';

  @override
  String get poiPointDeVue => 'Viewpoints';

  @override
  String get poiGare => 'Stations';

  @override
  String get searchInvalid => 'Invalid search.';

  @override
  String get searchServiceUnavailable =>
      'Search service unavailable, try again later.';

  @override
  String get poiUnavailable =>
      'Points of interest unavailable, try again later.';

  @override
  String get searchNetwork => 'Search failed, check your connection.';

  @override
  String get contentRemovePhotoTitle => 'Remove the photo?';

  @override
  String get contentRemoveNoteTitle => 'Remove the note?';

  @override
  String get contentRemovePhotoMessage =>
      'The photo will be deleted from the trip.';

  @override
  String get contentRemoveNoteMessage => 'The text of this note will be lost.';

  @override
  String get contentTitleHint => 'Title';

  @override
  String get contentNoteHint => 'Write here…';

  @override
  String get contentCaptionHint => 'Photo caption…';

  @override
  String get contentUnavailable => 'Content unavailable';

  @override
  String get contentEmpty => 'No content';

  @override
  String get contentHelpTooltip => 'How to compose the content';

  @override
  String get contentHelpGesturesList =>
      'Drag a block\'s handle to move it. Tap a block to write in it or remove it.';

  @override
  String get contentHelpIntro =>
      'Add photos and notes: their order is the one your readers will see. The first photo is the cover, the first note the description.';

  @override
  String get contentPreview => 'Preview';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonAdd => 'Add';

  @override
  String get contentBlankPage => 'Blank page';

  @override
  String get contentPhoto => 'Photo';

  @override
  String get contentNote => 'Note';

  @override
  String get contentEditSaveFailed => 'The edit could not be saved';

  @override
  String get contentRetouch => 'Edit';

  @override
  String get contentCaption => 'Caption';

  @override
  String unfollowConfirm(String name) {
    return 'Unfollow $name?';
  }

  @override
  String unfollowFailed(String name) {
    return 'Could not unfollow $name.';
  }

  @override
  String followFailed(String name) {
    return 'Could not follow $name.';
  }

  @override
  String get followFollowing => 'Following';

  @override
  String get followFollow => 'Follow';

  @override
  String get createProfileTitle => 'Welcome!';

  @override
  String get createProfileSubtitle => 'Let\'s create your profile';

  @override
  String get createProfileExplanation =>
      'Choose the name you will be known by in the app.';

  @override
  String get createProfileInProgress => 'Creating...';

  @override
  String get commonContinue => 'Continue';

  @override
  String get createTripTitle => 'Create a trip';

  @override
  String get createTripSubtitle => 'Plan your next adventure.';

  @override
  String get createTripNew => 'New trip';

  @override
  String get tripDeleteUntitledTitle => 'Delete this trip?';

  @override
  String tripDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get tripDeleteMessage =>
      'The route, the description and the photos will be lost.';

  @override
  String get tripNoDescription => 'No description';

  @override
  String get tripOptions => 'Trip options';

  @override
  String get tripChangeStatus => 'Change status';

  @override
  String get tripLibraryEmpty => 'No trips yet.';

  @override
  String get tripLibraryTitle => 'Trips';

  @override
  String tripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '$count trip',
    );
    return '$_temp0';
  }

  @override
  String get tripLibraryLoadFailed => 'Could not load the trips.';

  @override
  String get editProfileTitle => 'Edit my profile';

  @override
  String get bioLabel => 'Bio';

  @override
  String get bioHint => 'Introduce yourself...';

  @override
  String get commonSave => 'Save';

  @override
  String get bioEmpty => 'No bio yet.';

  @override
  String get editProfileTooltip => 'Edit profile';

  @override
  String get myProfile => 'My profile';

  @override
  String get profile => 'Profile';

  @override
  String get followingEmpty => 'Not following anyone yet.';

  @override
  String get followersEmpty => 'No followers yet.';

  @override
  String get listLoadFailed => 'Could not load the list.';

  @override
  String get favorites => 'Favorites';

  @override
  String get following => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get profileNotFound => 'This profile could not be found.';

  @override
  String get userSearchTitle => 'Find a user';

  @override
  String get userSearchHint => 'Username…';

  @override
  String get commonClear => 'Clear';

  @override
  String get userSearchIdle => 'Type the beginning of a name to find a user.';

  @override
  String userSearchNoResult(String query) {
    return 'No user name starts with “$query”.';
  }

  @override
  String get commonShowMore => 'Show more';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutFailed => 'Could not sign out.';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountMessage =>
      'Your profile, trips, notes and photos will be erased immediately and permanently.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get backendReconnecting => 'Reconnecting…';

  @override
  String get backendOffline => 'Offline';

  @override
  String get backendStillOffline => 'Still offline';

  @override
  String get backendReconnected => 'Back online';

  @override
  String get backendReconnectingSemantics => 'Reconnecting to the server';

  @override
  String get backendOfflineSemantics => 'Server unreachable. Tap to retry.';

  @override
  String get updateAvailable => 'New version available';

  @override
  String updateAvailableVersion(String version) {
    return 'New version available ($version)';
  }

  @override
  String get updateDownload => 'Download';

  @override
  String get navHome => 'Home';

  @override
  String get homeNeedsAccount => 'Sign in to find your trips here.';

  @override
  String get tripsShowCards => 'Show as cards';

  @override
  String get tripsShowCompactList => 'Show as compact list';

  @override
  String get filterTrips => 'Filter trips';

  @override
  String get filterMainMobility => 'Main transport';

  @override
  String get filterDuration => 'Duration';

  @override
  String get filterDistance => 'Distance';

  @override
  String get filterAny => 'Any';

  @override
  String filterAtLeast(String value) {
    return '$value or more';
  }

  @override
  String filterAtMost(String value) {
    return 'Up to $value';
  }

  @override
  String filterBetween(String min, String max) {
    return '$min to $max';
  }

  @override
  String get filterReset => 'Reset';

  @override
  String get filterApply => 'Apply';

  @override
  String get atlasNoTripForFilters =>
      'No trip matches these filters here.\nWiden them, or pick another territory.';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navDiscover => 'Discover';

  @override
  String get feedForYou => 'For you';

  @override
  String get feedTrending => 'Trending';

  @override
  String get feedLatest => 'Latest';

  @override
  String get feedLoadFailed => 'Could not load the trips.\nPull to retry.';

  @override
  String get feedFollowingNeedsAccount =>
      'Sign in to see new trips from the accounts you follow.';

  @override
  String get feedFollowingEmpty => 'No trips from the accounts you follow yet.';

  @override
  String get territoryWorld => 'World';

  @override
  String get territoryContinent => 'Continent';

  @override
  String get territoryCountry => 'Country';

  @override
  String get territoryRegion => 'Region';

  @override
  String get territorySubregion => 'County';

  @override
  String get territoryLocality => 'Municipality';

  @override
  String territoriesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count territories selected',
      one: '$count territory selected',
    );
    return '$_temp0';
  }

  @override
  String get atlasNoTripAtScale =>
      'No trips at this scale.\nTry a wider or a finer scale.';

  @override
  String get territorySearchHint => 'A continent, a country, a region…';

  @override
  String get searchInProgress => 'Searching…';

  @override
  String get territorySearchEmpty => 'No territory';

  @override
  String get atlasUnavailable => 'Atlas unavailable';

  @override
  String get atlasEmpty => 'No territory imported';

  @override
  String atlasGoUpTo(String name) {
    return 'Go up to $name';
  }

  @override
  String get baseMapTitle => 'Base map';

  @override
  String get baseMapHighlight => 'Highlight';

  @override
  String get baseMapPastel => 'Pastel';

  @override
  String get baseMapNight => 'Night';

  @override
  String get baseMapSatellite => 'Satellite';

  @override
  String get networkWalk => 'Hiking trails';

  @override
  String get networkBike => 'Cycle paths';

  @override
  String get networkTrain => 'Railways';

  @override
  String get networkFerry => 'Ferry lines';

  @override
  String get networkBus => 'Bus lines';

  @override
  String get pathUnnamed => 'No known name for this line';

  @override
  String get pathUnavailable => 'Name unavailable, try again later.';

  @override
  String get pathCycleway => 'Cycle path, not on a major cycle route';

  @override
  String get pathTrail => 'Path, not on a waymarked trail';

  @override
  String get familyAll => 'All';

  @override
  String get familyGrPays => 'Regional GR';

  @override
  String get familyCompostelle => 'Camino de Santiago';

  @override
  String get familyEuropeanPaths => 'European paths (E)';

  @override
  String get poiZoomIn => 'Zoom in to see points of interest';

  @override
  String get poiZoomInForOthers =>
      'Zoom in to see the other points of interest';

  @override
  String get poiLayerUnavailable => 'Points of interest unavailable';

  @override
  String get routeTraceUnavailable => 'Route line unavailable';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get poiZoomToSeeAll => 'Zoom in to see them all';

  @override
  String get poiShowOnMap => 'Show on the map';

  @override
  String get osmAttribution => 'Data © OpenStreetMap contributors';

  @override
  String get bikesYes => 'Bikes allowed';

  @override
  String get bikesSome =>
      'Bikes allowed under conditions: check with the operator';

  @override
  String get bikesNo => 'No bikes';

  @override
  String get bikesUnknown => 'Bikes: unknown';

  @override
  String get coachAttribution =>
      'Coaches: FlixBus and BlaBlaCar Bus (ODbL), Entur (NLOD), National Transport Authority (CC BY 4.0)';

  @override
  String get locateMe => 'Show my location';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get recent => 'Recent';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get navMap => 'Map';

  @override
  String get navPeople => 'People';

  @override
  String get commonBack => 'Back';

  @override
  String loadError(String error) {
    return 'Loading error: $error';
  }

  @override
  String get placeSearchHint => 'Place, campsite, person…';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchHere => 'In this area';

  @override
  String get searchTripsHere => 'Trips by other users';

  @override
  String get tripsLayer => 'Trips';

  @override
  String get tripsLayerEmpty => 'No trips in this area';

  @override
  String get tripsLayerUnavailable => 'Trips unavailable';

  @override
  String get search => 'Search';

  @override
  String get authorProfile => 'Author\'s profile';

  @override
  String profileOf(String name) {
    return '$name\'s profile';
  }

  @override
  String get cursorDrawFromHere => 'Draw from here';

  @override
  String get cursorTraceFromHere => 'Trace from here';

  @override
  String get cursorComputeToHere => 'Route to here';

  @override
  String get cursorStraightToHere => 'Straight line to here';

  @override
  String get cursorRouteStart => 'Start of the route';

  @override
  String get cursorRouteEnd => 'End of the route';

  @override
  String get cursorOnRoute => 'On the route';

  @override
  String get cursorCreateWaypoint => 'Create a waypoint here';

  @override
  String get cursorCreatePin => 'Create a pin here';

  @override
  String get cursorMoveOrigin => 'Move the start here';

  @override
  String get cursorFindRoute => 'Find a route';

  @override
  String get tripLoadFailed => 'Could not load the trip';

  @override
  String get tripDeletedByAuthor => 'This trip was deleted by its author';

  @override
  String tripDeletedByAuthorTitled(String title) {
    return '“$title” was deleted by its author';
  }

  @override
  String get notebookTitle => 'Trip notebook';

  @override
  String get originOnlyHint =>
      'This trip only has its start. Trace from it, or search for a place to go to.';

  @override
  String get originMove => 'Move the start';

  @override
  String get originTraceFrom => 'Trace from';

  @override
  String get backToDay => 'Day';

  @override
  String get backToTrip => 'Trip';

  @override
  String get tripNoContentYet => 'This trip has no content yet';

  @override
  String get tripEdit => 'Edit the trip';

  @override
  String get mobility => 'Mode of travel';

  @override
  String get backToTripTooltip => 'Back to the trip';

  @override
  String get toolPencil => 'Pencil';

  @override
  String get toolLines => 'Lines';

  @override
  String get toolEraser => 'Eraser';

  @override
  String get magnetOn => 'Magnet on: lines snap to the roads';

  @override
  String get magnetOff => 'Magnet off: free drawing';

  @override
  String get magnetNoNetwork =>
      'Magnet: nothing to follow for this mode of travel';

  @override
  String get magnetNoWay => 'Nothing to follow here, line not snapped';

  @override
  String get magnetOffline => 'Network unavailable, line not snapped';

  @override
  String get magnetSlow => 'Snapping took too long, line not snapped';

  @override
  String get magnetFailed => 'Snapping failed, line not snapped';

  @override
  String pencilLayer(String layer, String mobility) {
    return '$layer · $mobility';
  }

  @override
  String pencilContinues(String layer) {
    return 'Extends $layer';
  }

  @override
  String pencilRedraws(String layer) {
    return 'Redraws $layer';
  }

  @override
  String pencilNewLayer(String mobility) {
    return 'New layer · $mobility';
  }

  @override
  String pencilNewLayerAfter(String mobility, String layer) {
    return 'New layer · $mobility, following $layer';
  }

  @override
  String pencilNewLayerFrom(String mobility, String layer) {
    return 'New layer · $mobility, from $layer';
  }

  @override
  String get pencilIdle => 'Draw from a line or the route';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get pinPlace => 'Place a pin';

  @override
  String get routeExtendToHere => 'Extend the route to here';

  @override
  String get pointDelete => 'Delete the point';

  @override
  String get annotationUndocumentedPath => 'Undocumented path';

  @override
  String get annotationImpassable => 'Impassable';

  @override
  String get annotationHazard => 'Hazard';

  @override
  String get annotationScenic => 'Viewpoint';

  @override
  String annotationHint(String type) {
    return 'Annotation: $type';
  }

  @override
  String get annotationPlaceHint => 'Tap the map to place the annotation.';

  @override
  String get waypointAdjustHint =>
      'Drag the waypoint or its anchor to adjust it.';

  @override
  String get waypointDetachToPin => 'Detach as a pin';

  @override
  String get waypointDelete => 'Delete the waypoint';

  @override
  String get waypointDeleteTitle => 'Delete this waypoint?';

  @override
  String get waypointDeleteMessage =>
      'It disappears from the trip, along with its stop if it has one.';

  @override
  String gpsRecordFailed(String reason) {
    return 'The track could not be saved: $reason';
  }

  @override
  String gpsConfrontFailed(String reason) {
    return 'Comparison failed: $reason';
  }

  @override
  String get gpsTrackTitle => 'GPS track';

  @override
  String get gpsTrackKept => 'The track is kept as a geolocated layer.';

  @override
  String get gpsNoItinerary =>
      'The trip does not follow an itinerary: nothing to compare. Follow a composed layer so the track can validate it.';

  @override
  String get gpsNotFollowing =>
      'The track does not follow the itinerary anywhere ahead of the route.';

  @override
  String get gpsFollowing =>
      'The track follows the itinerary ahead of the route: the route can advance to the last point followed.';

  @override
  String get gpsNoDetour => 'No detour from the itinerary.';

  @override
  String get gpsAdvanceRoute => 'Advance the route';

  @override
  String gpsDetour(int number) {
    return 'Detour $number';
  }

  @override
  String get gpsDetourOpen =>
      'The track leaves the itinerary and does not rejoin it.';

  @override
  String gpsDetourRejoins(String distance) {
    return 'Leaves the itinerary and rejoins it $distance further on, as the crow flies.';
  }

  @override
  String get gpsAdopt => 'Adopt';

  @override
  String get gpsRecording => 'GPS recording in progress…';

  @override
  String gpsPointsRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points recorded',
      one: '$count point recorded',
    );
    return '$_temp0';
  }

  @override
  String get gpsCancelTitle => 'Cancel the recording?';

  @override
  String get gpsCancelMessage => 'The GPS track will be lost.';

  @override
  String get gpsCancelConfirm => 'Cancel the recording';

  @override
  String get gpsAsLayer => 'As a layer';

  @override
  String get routeComputing => 'Calculating the route…';

  @override
  String get routeAdvanceFailed => 'The route could not advance';

  @override
  String get routeRetreatFailed => 'The route could not move back';

  @override
  String get routeFollowFailed => 'The route could not follow';

  @override
  String actionFailed(String action, String reason) {
    return '$action: $reason';
  }

  @override
  String layerCreateFailed(String error) {
    return 'The layer could not be created: $error';
  }

  @override
  String get pinToWaypointFailed => 'The pin could not join the route';

  @override
  String get waypointToPinFailed => 'The waypoint could not leave the route';

  @override
  String get layerNotTouchingAssembly =>
      'This layer does not touch the assembly, neither end to end nor at a junction.';

  @override
  String get layerMergeTooFew => 'Select at least two layers to merge.';

  @override
  String get layerMergeImpossible =>
      'These layers cannot be merged: they must have the same mode of travel and touch end to end, or one must rest on the other by both its ends.';

  @override
  String get layerComposeTooFew => 'Select at least two layers.';

  @override
  String get layerComposeNotChained =>
      'These layers do not touch, neither end to end nor at a junction in the middle of one of them.';

  @override
  String get layerFolderInFolder => 'A folder cannot go into another folder.';

  @override
  String get layerNewFolder => 'New folder';

  @override
  String get layerLeaveFolder => 'Move out of the folder';

  @override
  String get layerNameFolder => 'Name the folder';

  @override
  String get layerName => 'Rename';

  @override
  String layerFolderNumbered(int number) {
    return 'Folder $number';
  }

  @override
  String layerNumbered(int number) {
    return 'Layer $number';
  }

  @override
  String layerAssemblyNumbered(int number) {
    return 'Assembly $number';
  }

  @override
  String get layerFolderEmpty => 'Empty folder';

  @override
  String layerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count layers',
      one: '$count layer',
    );
    return '$_temp0';
  }

  @override
  String get layerFollowedItinerary =>
      'Followed itinerary: the route advances along it';

  @override
  String layerAssemblyOf(int count) {
    return 'Assembly of $count layers, left unchanged';
  }

  @override
  String get layerFreeLine => 'Free line';

  @override
  String layerOfficialRoute(String name) {
    return 'From the official route $name';
  }

  @override
  String get layersEmpty => 'No layers: draw with the pencil to create one.';

  @override
  String get layersTitle => 'Layers';

  @override
  String get layerDeleteSelection =>
      'Delete (folders and assemblies with their layers)';

  @override
  String get layerMerge => 'Merge into a single layer';

  @override
  String get layerFile => 'Move to a folder';

  @override
  String get layerAssemble => 'Assemble, leaving them unchanged';

  @override
  String get layerToggleVisibility => 'Hide or show';

  @override
  String get selectionClose => 'Close the selection';

  @override
  String get itineraryUnfollow => 'Stop following this itinerary';

  @override
  String get itineraryFollow => 'Follow this itinerary';

  @override
  String get layerDisassemble => 'Disassemble (the layers remain)';

  @override
  String get layerConfront => 'Compare with the followed itinerary';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonShow => 'Show';

  @override
  String get pinUntitled => 'Untitled pin';

  @override
  String get pinAttachToRoute => 'Attach to the route';

  @override
  String get pinDelete => 'Delete the pin';

  @override
  String get pinOnLayer =>
      'Placed on a layer: it will become a waypoint when the route passes through it.';

  @override
  String get pinDeleteTitle => 'Delete this pin?';

  @override
  String get pinDeleteMessage => 'It will disappear from the trip.';

  @override
  String get pinEditTitle => 'Edit the pin';

  @override
  String get dayUnnumbered => 'Day';

  @override
  String dayNumbered(int number) {
    return 'Day $number';
  }

  @override
  String get dayPrevious => 'Previous day';

  @override
  String get dayNext => 'Next day';

  @override
  String get legPrevious => 'Previous leg';

  @override
  String get legNext => 'Next leg';

  @override
  String get leg => 'Leg';

  @override
  String get legGone => 'This leg no longer exists: the route has changed.';

  @override
  String get contentAvailableAfterStay =>
      'Content available once the stop is saved.';

  @override
  String get ascent => 'Elevation gain';

  @override
  String get descent => 'Elevation loss';

  @override
  String get waypointPrevious => 'Previous waypoint';

  @override
  String get waypointNext => 'Next waypoint';

  @override
  String get newPosition => 'New position';

  @override
  String get stageEnd => 'End of stage';

  @override
  String get originPlaceHint =>
      'Tap the map or search for a place to set the start.';

  @override
  String get originAdjustHint => 'Move the point to adjust the start.';

  @override
  String get originStartHere => 'Start here';

  @override
  String get originDragHint => 'Drag on the map to move the start.';

  @override
  String get commonDone => 'Done';

  @override
  String get tripTitleLabel => 'Trip title';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonCreate => 'Create';

  @override
  String get startTripHere => 'Start a trip here';

  @override
  String get addToTrip => 'Add to a trip';

  @override
  String addedToTrip(String title) {
    return 'Added to “$title”';
  }

  @override
  String get yourLocation => 'Your location';

  @override
  String get roadMotorway => 'Motorway';

  @override
  String get roadTrunk => 'Expressway';

  @override
  String get roadPrimary => 'Main road';

  @override
  String get roadSecondary => 'Secondary road';

  @override
  String get roadTertiary => 'Minor road';

  @override
  String get roadLocal => 'Street or local road';

  @override
  String get roadService => 'Service road';

  @override
  String get roadTrack => 'Track';

  @override
  String get roadMountainBike => 'Off-road (MTB)';

  @override
  String get roadCycleway => 'Cycle path';

  @override
  String get roadPath => 'Trail or footpath';

  @override
  String get roadSteps => 'Steps';

  @override
  String get roadFerry => 'Ferry';

  @override
  String get roadOther => 'Other';

  @override
  String get surfacePavedSmooth => 'Smooth pavement';

  @override
  String get surfacePaved => 'Paved';

  @override
  String get surfacePavedRough => 'Rough pavement';

  @override
  String get surfaceCompacted => 'Compacted dirt';

  @override
  String get surfaceDirt => 'Dirt';

  @override
  String get surfaceGravel => 'Gravel';

  @override
  String get surfacePath => 'Trail';

  @override
  String get surfaceImpassable => 'Impassable';

  @override
  String get surfaceUnknown => 'Unknown';

  @override
  String get cycleSeparated => 'Cycle track';

  @override
  String get cycleLane => 'Cycle lane';

  @override
  String get cycleShared => 'Shared lane';

  @override
  String get cycleNone => 'No infrastructure';

  @override
  String get insightsRecomputeFailed =>
      'The recalculation failed, try again in a moment.';

  @override
  String get insightsLoadFailed => 'Could not load the route details.';

  @override
  String get insightsTitle => 'Route';

  @override
  String get insightsNotComputed =>
      'Elevation and road types have not been calculated yet.';

  @override
  String get insightsCompute => 'Calculate';

  @override
  String get insightsStale =>
      'The route has changed since the last calculation: these values may be out of date.';

  @override
  String get insightsRecompute => 'Recalculate';

  @override
  String get insightsNoElevation => 'No elevation data for this route.';

  @override
  String get insightsElevationFailed =>
      'The elevation could not be calculated.';

  @override
  String get insightsNoWays =>
      'No roads to analyze: the line is freehand or off the network.';

  @override
  String get insightsWaysFailed => 'The road types could not be calculated.';

  @override
  String get insightsRoadKind => 'Road type';

  @override
  String get insightsCycle => 'Cycling infrastructure';

  @override
  String get insightsSurface => 'Surface';

  @override
  String insightsCoverage(int percent) {
    return 'Known for $percent% of the route: the rest is freehand or off the network.';
  }

  @override
  String get insightsOthers => 'Others';

  @override
  String shareOfLength(int percent, String distance) {
    return '$percent% · $distance';
  }

  @override
  String get errorBadInput => 'One of the values entered is not accepted.';

  @override
  String get errorOutdatedApp =>
      'The server no longer understands this version of the app. Please update it.';

  @override
  String get errorCannotFollowSelf => 'You cannot follow yourself.';

  @override
  String get errorStayAlreadyHere =>
      'There is already a stop at this waypoint.';

  @override
  String errorStayNightsOutOfRange(int min, int max) {
    return 'A stop lasts from $min to $max nights.';
  }

  @override
  String get errorDayOutOfStay => 'This day does not belong to the stop.';

  @override
  String get errorInvalidSketch => 'This line is not valid.';

  @override
  String get errorInvalidComposition => 'This assembly is not valid.';

  @override
  String get errorInsightsUnavailable =>
      'The route details are unavailable for the moment.';

  @override
  String get errorServer => 'The server ran into an error. Try again later.';
}
