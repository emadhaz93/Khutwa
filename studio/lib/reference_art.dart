part of 'main.dart';

// Keep the owner's staircase mark for both the launcher and the in-app brand.
const referenceLogo='UklGRooDAABXRUJQVlA4IH4DAAAwEwCdASpgAGAAPpE+l0glo6IhNHWZ2LASCWQDsBxMTzfqzdM51pfVrnHPNo03ZZDNkZd84igX4WP5yopjH0Mvkoz7CcRD6DvquqEDjkkBcEbG5VStO6bOUOJ6aPHeLIYP4mnu+NwRj5OVg93fVL3+w72Sd2N+DNpVyxvXMs/xyd5w3V92sFjRuZFgCUOyy8Nt0S3p4eG0DigNbKv2tL9KecAA/vV2gntpgawhK2JXh761SSRlotG1cw0P4pPnbz/UD0ewc/p3M7lnAQt0bs97wP0L4KArEJ/8FHW7C+TdXoGQaaWqe2Q+huGQ+KfBctJTIwSpeD+/6qNZcDISTe1A+qeF7lzLMvzyO8v8ILDqBBlcRkvb/ixxCuahp9P2WbKx/bmP0cQMfUCAF44zJxm7ZanLKRoEPKsR6zdVojT2alVsKrQh3n4aONB9PfD4CZ+cCTodglq4JWZ6cVpWs5oU3yG919gzYJSm313w/qbN6mxhF1ogbR1yZhD5U9hXegyVHBIBr/Jg2MGzFtNPtp7cJt8H/QMx45+ah2DObvoE63R361sSkz2Z36pL51AeXRM1TdxImgDEka/PiIjXpA3Rf9sFlk2psleq4a3qTtN2MAM3jcT3/id0XBPxvGe7fY3dP+opiBt/ekfy52d8Qo5WvdcV+9ol0c8r8WlnjpUKcIXuPr/oiApwspUbknjN0eIVSKEx2Z39OhscxtoWciFlxJk5838IbTfMHu3iU4pOQMeaUQH7ACoRoD2l2L+I4NzcL759YHb9SNA1z2c7JD/qkxADd/voyJJtRhkjKnq4utDWX+cnFyCRxWcZ9riKmkvNHq88/z/RgDem279p9O1k7spUcYSVQxcbX7CO29Zxn610T2MoNJhNidz578WbwZSQwv30jEhktmHBpvkUB9pb2/AYB9dUOqRJvb2Yf7hEuJH2JWgFJ+eWNwL3/Y/NW654ArrcTbp9TsVQ+sz7/BesN9zArPQbkzqRqiuNENBoBW+vo/mDSG33sUZIdpAQ6VQIlyk/BYKYjWtBknN87y3jQRDK0/TzDX/h2LbRH8ylysz63bOfbrndrgbTbSzYKWHUVqnm+GEZuoJK6Otd0vi5mqdqAaij4x0NVduDvMo81AvQ8+kJVTC4H37SDJI42l+e2PMm4quobMbGBeKhpSY3VK58svnbLccoYIyAAAA=';
final logoBytes = base64Decode(referenceLogo);
const berlinArt = 'assets/art/lina-berlin.webp';
const cafeArt = 'assets/art/lina-cafe.webp';

Widget brandLogo({double size = 64}) => ClipRRect(
  borderRadius: BorderRadius.circular(size * .22),
  child: Image.memory(logoBytes, width: size, height: size, fit: BoxFit.cover),
);

Widget berlinPicture({double height = 180}) => Image.asset(
  berlinArt, width: double.infinity, height: height, fit: BoxFit.cover,
  alignment: const Alignment(-.42, -.35), excludeFromSemantics: true,
);
