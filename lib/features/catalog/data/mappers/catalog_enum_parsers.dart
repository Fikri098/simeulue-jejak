import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';

AccessStatus parseAccessStatus(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'bermusim':
      return AccessStatus.bermusim;
    case 'perlu_panduan':
    case 'perlupanduan':
      return AccessStatus.perluPanduan;
    case 'akses_terbatas':
    case 'aksesterbatas':
      return AccessStatus.aksesTerbatas;
    case 'ditutup':
      return AccessStatus.ditutup;
    case 'terbuka':
    default:
      return AccessStatus.terbuka;
  }
}

String accessStatusToDb(AccessStatus status) {
  switch (status) {
    case AccessStatus.terbuka:
      return 'terbuka';
    case AccessStatus.bermusim:
      return 'bermusim';
    case AccessStatus.perluPanduan:
      return 'perlu_panduan';
    case AccessStatus.aksesTerbatas:
      return 'akses_terbatas';
    case AccessStatus.ditutup:
      return 'ditutup';
  }
}

String accessStatusLabel(AccessStatus status) {
  switch (status) {
    case AccessStatus.terbuka:
      return 'Terbuka';
    case AccessStatus.bermusim:
      return 'Bermusim';
    case AccessStatus.perluPanduan:
      return 'Perlu panduan';
    case AccessStatus.aksesTerbatas:
      return 'Akses terbatas';
    case AccessStatus.ditutup:
      return 'Ditutup';
  }
}

TransportMode parseTransportMode(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'mobil':
      return TransportMode.mobil;
    case 'jalan_kaki':
    case 'jalankaki':
      return TransportMode.jalanKaki;
    case 'kapal':
      return TransportMode.kapal;
    case 'motor':
    default:
      return TransportMode.motor;
  }
}

String transportModeToDb(TransportMode mode) {
  switch (mode) {
    case TransportMode.motor:
      return 'motor';
    case TransportMode.mobil:
      return 'mobil';
    case TransportMode.jalanKaki:
      return 'jalan_kaki';
    case TransportMode.kapal:
      return 'kapal';
  }
}

String transportModeLabel(TransportMode mode) {
  switch (mode) {
    case TransportMode.motor:
      return 'Motor';
    case TransportMode.mobil:
      return 'Mobil';
    case TransportMode.jalanKaki:
      return 'Jalan kaki';
    case TransportMode.kapal:
      return 'Kapal';
  }
}

int costLevelFromRange(String? range) {
  switch (range?.trim().toLowerCase()) {
    case 'sedang':
      return 1;
    case 'mahal':
    case 'tinggi':
      return 2;
    default:
      return 0;
  }
}
