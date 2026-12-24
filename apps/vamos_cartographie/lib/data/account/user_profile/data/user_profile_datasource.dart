import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:stored_file_application/domain/stored_file_model.dart';
import 'package:user_profile_application/user_profile_application.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/graphql/__generated__/user_profile_queries.var.gql.dart';

import "graphql/graphql.dart";
import 'package:ferry/ferry.dart';
import 'package:vamos_cartographie/core/network/network.dart';

class UserProfileDatasource {
  final Client ferryClient;

  UserProfileDatasource(this.ferryClient);
  Future<GGetMeData_me> getMe() async {
    final data = await ferryClient.execute(GGetMeReq());
    return data.me;
  }

  Future<GUserProfileDetailsData> getUser(UserId userId) async {
    final data = await ferryClient.execute(
      GGetUserReq(vars: GGetUserVars(userId: userId.value)),
    );
    return data.user;
  }

  Future<List<GUserProfileDetailsData>> getFollowers(UserId userId) async {
    final data = await ferryClient.execute(
      GGetFollowersReq(vars: GGetFollowersVars(userId: userId.value)),
    );
    return data.followers;
  }

  Future<List<GUserProfileDetailsData>> getFollowing(UserId userId) async {
    final data = await ferryClient.execute(
      GGetFollowingReq(vars: GGetFollowingVars(userId: userId.value)),
    );
    return data.following;
  }

  /// Profils dont le nom commence par [prefix] (insensible à la casse).
  /// Toujours réseau : les résultats évoluent avec les inscriptions.
  Future<List<GUserProfileDetailsData>> searchUsers(
    String prefix, {
    int offset = 0,
    int limit = 20,
  }) async {
    final data = await ferryClient.execute(
      GSearchUsersReq(
        fetchPolicy: FetchPolicy.NetworkOnly,
        vars: GSearchUsersVars(prefix: prefix, offset: offset, limit: limit),
      ),
    );
    return data.searchUsers;
  }

  Future<GCreateProfileResult> createProfile(String profileName) async {
    final response = await ferryClient.execute(
      GCreateProfileReq(vars: GCreateProfileVars(profileName: profileName)),
    );

    return response.createProfile;
  }

  Future<GUserProfileDetailsData> updateProfile({
    String? bio,
    StoredFileId? fileId,
  }) async {
    final data = await ferryClient.execute(
      GUpdateProfileReq(
        vars: GUpdateProfileVars(
          input: GUpdateUserProfileInput(
            bio: (bio != null) ? Value.present(bio) : Value.absent(),
            profilePicture: (fileId != null)
                ? Value.present(fileId.value)
                : Value.absent(),
          ),
        ),
      ),
    );
    return data.updateProfile;
  }

  /// Le serveur efface aussi les photos une à une : c'est plus long qu'une
  /// requête ordinaire.
  Future<void> deleteAccount() => ferryClient.execute(
    GDeleteAccountReq(),
    timeout: const Duration(seconds: 60),
  );

  Future<GUserProfileDetailsData> followUser(UserId userId) async {
    final data = await ferryClient.execute(
      GFollowUserReq(vars: GFollowUserVars(userId: userId.value)),
    );
    return data.followUser;
  }

  Future<GUserProfileDetailsData> unfollowUser(UserId userId) async {
    final data = await ferryClient.execute(
      GUnFollowUserReq(vars: GUnFollowUserVars(userId: userId.value)),
    );
    return data.unfollowUser;
  }
}
