import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:user_profile_application/user_profile_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/data.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/user_profile_failures.dart';

class UserProfileRepository {
  final UserProfileDatasource remote;
  UserProfileRepository(this.remote);

  Future<Either<Failure, Me>> getMeProfile() async {
    return guard(() async {
      final me = await remote.getMe();
      return me.toMeProfileModel();
    });
  }

  Future<Either<Failure, UserProfile>> getUser(UserId userId) async {
    return guard(() async {
      final user = await remote.getUser(userId);
      return user.toUserProfileModel();
    });
  }

  Future<Either<Failure, Me>> createProfile(String profileName) async {
    final res = await guard(() async {
      return await remote.createProfile(profileName);
    });

    return res.fold((f) => Left(f), (data) {
      return switch (data) {
        CreateProfileSuccessData(:final GUserProfileDetailsData profile) =>
          Right(profile.toMeProfileModel()),
        CreateProfileErrorData(:final code) => switch (code) {
          GCreateProfileErrorCode.USERNAME_ALREADY_TAKEN => Left(
            UsernameAlreadyTakenFailure(),
          ),
          GCreateProfileErrorCode.INVALID_USERNAME => Left(
            InvalidUsernameFailure(),
          ),
          _ => Left(ProfileCreationFailed()),
        },
        _ => Left(ProfileCreationFailed()),
      };
    });
  }

  Future<Either<Failure, Me>> updateProfile({
    String? bio,
    StoredFileId? fileId,
  }) async {
    return await guard(() async {
      final d = await remote.updateProfile(bio: bio, fileId: fileId);
      return d.toMeProfileModel();
    });
    // return switch (data) {
    //   CreateProfileSuccessData(:final profile) => Right(
    //     profile.toMeProfileModel(),
    //   ),
    //   CreateProfileErrorData(:final code) => switch (code) {
    //     _ => Left(ProfileUpdateFailed()),
    //   },
    //   _ => Left(ProfileUpdateFailed()),
    // };
    // });
  }

  Future<Either<Failure, void>> deleteAccount() => guard(remote.deleteAccount);

  Future<Either<Failure, List<UserProfile>>> getFollowers(UserId userId) async {
    return await guard(() async {
      final d = await remote.getFollowers(userId);
      return d.map((m) => m.toUserProfileModel()).toList();
    });
  }

  Future<Either<Failure, List<UserProfile>>> getFollowing(UserId userId) async {
    return await guard(() async {
      final d = await remote.getFollowing(userId);
      return d.map((m) => m.toUserProfileModel()).toList();
    });
  }

  /// Utilisateurs dont le nom commence par [prefix]. Un préfixe vide ne fait
  /// pas d'appel réseau.
  Future<Either<Failure, List<UserProfile>>> searchUsers(
    String prefix, {
    int offset = 0,
    int limit = 20,
  }) async {
    final trimmed = prefix.trim();
    if (trimmed.isEmpty) return Right([]);

    return await guard(() async {
      final d = await remote.searchUsers(trimmed, offset: offset, limit: limit);
      return d.map((m) => m.toUserProfileModel()).toList();
    });
  }

  Future<Either<Failure, UserProfile>> followUser(UserId userId) async {
    return await guard(() async {
      final d = await remote.followUser(userId);
      return d.toUserProfileModel();
    });
  }

  Future<Either<Failure, UserProfile>> unfollowUser(UserId userId) async {
    return await guard(() async {
      final d = await remote.unfollowUser(userId);
      return d.toUserProfileModel();
    });
  }
}
