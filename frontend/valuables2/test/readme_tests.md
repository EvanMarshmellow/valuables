Tests are grouped by main testing group, such as models, services, utils, widgets, etc. If more categories arise, more can be added. In these groups, there are more specific testing suites, testing specific functions and utilities of the app. These are given a group, named appropriately, and a test description, that should fully describe what is being tested and what the correct return is. 

To make more tests, you should determine which main testing group what you want to test falls under, if none, create your own folder that accurately describes the testing group. Then, create a file named following the *_test.dart naming convention. This is used by Flutter for testing. Ex: found_item_test.dart in the test/models folder. 

A file typically looks like:

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('', () {
    test('', () {
        // Arrange
        Create variables to pass in as parameters for functions you want to test
        // Act
        Call the function you want to test with parameters
        // Assert
        expect(return, expected)
    })
  })
}

To test:
flutter test

To run tests with code coverage:
flutter test --coverage

View coverage results in frontend/valuables2/coverage/lcov.info