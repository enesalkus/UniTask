import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Validates university emails correctly', () {
    const validEmail1 = 'student@st.amu.edu.pl';
    const validEmail2 = 'admin@put.edu.pl';
    const validEmail3 = 'pzx117130@student.poznan.merito.pl';
    const invalidEmail1 = 'student@gmail.com';
    const invalidEmail2 = 'user@amu.edu';

    expect(
      validEmail1.endsWith('.edu.pl') || validEmail1.endsWith('.merito.pl'),
      true,
    );
    expect(
      validEmail2.endsWith('.edu.pl') || validEmail2.endsWith('.merito.pl'),
      true,
    );
    expect(
      validEmail3.endsWith('.edu.pl') || validEmail3.endsWith('.merito.pl'),
      true,
    );
    expect(
      invalidEmail1.endsWith('.edu.pl') || invalidEmail1.endsWith('.merito.pl'),
      false,
    );
    expect(
      invalidEmail2.endsWith('.edu.pl') || invalidEmail2.endsWith('.merito.pl'),
      false,
    );
  });
}
