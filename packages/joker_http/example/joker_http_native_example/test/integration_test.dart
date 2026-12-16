import 'package:flutter_test/flutter_test.dart';
import 'package:joker_http_native_example/models.dart';
import 'package:joker_http_native_example/api_service.dart';
import 'package:joker_http_native_example/joker_config.dart';
import 'package:joker_http/joker_http.dart';

void main() {
  group('Integration Tests', () {
    late JsonPlaceholderService apiService;

    setUp(() {
      Joker.start();
      JokerConfiguration.setupStubs();
      apiService = JsonPlaceholderService();
    });

    tearDown(Joker.stop);

    group('End-to-End Data Flow', () {
      test('should fetch posts and their authors using Joker stubs', () async {
        // Act
        final posts = await apiService.getPosts();
        final users = await apiService.getUsers();

        // Assert
        expect(posts, isNotEmpty);
        expect(users, isNotEmpty);

        // Verify that we can match posts to users
        for (final post in posts) {
          final author = users.firstWhere(
            (user) => user.id == post.userId,
            orElse: () => User(
              id: -1,
              name: 'Not Found',
              username: 'notfound',
              email: 'notfound@example.com',
            ),
          );
          expect(author.id, isNot(equals(-1)));
          expect(author.name, isNotEmpty);
        }
      });

      test('should fetch comments for posts using Joker stubs', () async {
        // Act
        final posts = await apiService.getPosts();
        expect(posts, isNotEmpty);

        final firstPost = posts.first;
        final comments = await apiService.getPostComments(firstPost.id);

        // Assert
        expect(comments, isNotEmpty);
        for (final comment in comments) {
          expect(comment.postId, equals(firstPost.id));
          expect(comment.name, isNotEmpty);
          expect(comment.email, isNotEmpty);
          expect(comment.body, isNotEmpty);
        }
      });

      test('should handle multiple concurrent requests with Joker', () async {
        // Act - Make multiple concurrent requests
        final futures = <Future>[
          apiService.getPosts(),
          apiService.getUsers(),
          apiService.getPostComments(1),
        ];

        final results = await Future.wait(futures);

        // Assert
        final posts = results[0] as List<Post>;
        final users = results[1] as List<User>;
        final comments = results[2] as List<Comment>;

        expect(posts, isNotEmpty);
        expect(users, isNotEmpty);
        expect(comments, isNotEmpty);

        // Verify all comments belong to the post
        expect(comments.every((c) => c.postId == 1), isTrue);
      });
    });

    group('Mock Data', () {
      test('should provide realistic mock data for development', () async {
        // Act
        final posts = await apiService.getPosts();
        final users = await apiService.getUsers();
        final comments = await apiService.getPostComments(1);

        // Assert - Verify mock data is realistic and useful for development

        // Posts should have meaningful content
        expect(posts.length, greaterThanOrEqualTo(3));
        for (final post in posts) {
          expect(post.title.length, greaterThan(5));
          expect(post.body.length, greaterThan(20));
          expect(post.userId, greaterThan(0));
        }

        // Users should have complete profiles
        expect(users.length, greaterThanOrEqualTo(3));
        for (final user in users) {
          expect(user.name.length, greaterThan(2));
          expect(user.username.length, greaterThan(2));
          expect(user.email, contains('@'));
        }

        // Comments should be related to posts
        expect(comments.length, greaterThanOrEqualTo(2));
        for (final comment in comments) {
          expect(comment.postId, equals(1));
          expect(comment.name.length, greaterThan(3));
          expect(comment.email, contains('@'));
          expect(comment.body.length, greaterThan(10));
        }
      });
    });

    group('Behavior Tests', () {
      test(
        'should maintain state between requests within same session',
        () async {
          // Act - Make multiple requests in sequence
          final posts1 = await apiService.getPosts();
          final posts2 = await apiService.getPosts();
          final users1 = await apiService.getUsers();
          final users2 = await apiService.getUsers();

          // Assert - Results should be consistent
          expect(posts1.length, equals(posts2.length));
          expect(users1.length, equals(users2.length));

          for (int i = 0; i < posts1.length; i++) {
            expect(posts1[i].id, equals(posts2[i].id));
            expect(posts1[i].title, equals(posts2[i].title));
          }

          for (int i = 0; i < users1.length; i++) {
            expect(users1[i].id, equals(users2[i].id));
            expect(users1[i].name, equals(users2[i].name));
          }
        },
      );
    });

    group('Data Validation', () {
      test(
        'should validate that all stubbed data matches expected schema',
        () async {
          // Act
          final posts = await apiService.getPosts();
          final users = await apiService.getUsers();
          final comments = await apiService.getPostComments(1);

          // Assert - Validate schema compliance

          // Posts schema validation
          for (final post in posts) {
            expect(post.id, isA<int>());
            expect(post.userId, isA<int>());
            expect(post.title, isA<String>());
            expect(post.body, isA<String>());
            expect(post.id, greaterThan(0));
            expect(post.userId, greaterThan(0));
            expect(post.title, isNotEmpty);
            expect(post.body, isNotEmpty);
          }

          // Users schema validation
          for (final user in users) {
            expect(user.id, isA<int>());
            expect(user.name, isA<String>());
            expect(user.username, isA<String>());
            expect(user.email, isA<String>());
            expect(user.id, greaterThan(0));
            expect(user.name, isNotEmpty);
            expect(user.username, isNotEmpty);
            expect(user.email, contains('@'));
            expect(user.email, contains('.'));
          }

          // Comments schema validation
          for (final comment in comments) {
            expect(comment.postId, isA<int>());
            expect(comment.id, isA<int>());
            expect(comment.name, isA<String>());
            expect(comment.email, isA<String>());
            expect(comment.body, isA<String>());
            expect(comment.postId, equals(1));
            expect(comment.id, greaterThan(0));
            expect(comment.name, isNotEmpty);
            expect(comment.email, contains('@'));
            expect(comment.body, isNotEmpty);
          }
        },
      );
    });
  });
}
