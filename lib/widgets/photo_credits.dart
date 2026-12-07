/// Sumber foto sampul kegiatan dari Wikimedia Commons. Lisensi CC BY dan
/// CC BY-SA mewajibkan nama pembuat dan lisensinya ditampilkan.
class PhotoCredit {
  const PhotoCredit(this.file, this.title, this.author, this.license, this.source);
  final String file;
  final String title;
  final String author;
  final String license;
  final String source;
}

const photoCredits = [
  PhotoCredit(
    'pantai_1.jpg',
    'Admin Beach Cleanup for Earth Day (6615813)',
    'U.S. Navy photo by Seaman Apprentice Stevin Atkins',
    'Public domain',
    'https://commons.wikimedia.org/wiki/File:Admin_Beach_Cleanup_for_Earth_Day_(6615813).jpg',
  ),
  PhotoCredit(
    'pantai_2.jpg',
    'Admin Beach Cleanup for Earth Day (6615815)',
    'U.S. Navy photo by Seaman Apprentice Stevin Atkins',
    'Public domain',
    'https://commons.wikimedia.org/wiki/File:Admin_Beach_Cleanup_for_Earth_Day_(6615815).jpg',
  ),
  PhotoCredit(
    'mangrove_1.jpg',
    'Mangrove forest reforestation',
    'Irwandi wancaleu',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Mangrove_forest_reforestation.jpg',
  ),
  PhotoCredit(
    'mangrove_2.jpg',
    'Penanaman Mangrove oleh LindungiHutan untuk menghijaukan Indonesia',
    'Tim LindungiHutan',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Penanaman_Mangrove_oleh_LindungiHutan_untuk_menghijaukan_Indonesia.jpg',
  ),
  PhotoCredit(
    'sampah_1.jpg',
    'Pekerjaan Menaikan Sampah Ke Truk Dump Sampah Di TPS 3 R Bank Samiun Kebumen',
    'DARMAS BS 9',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Pekerjaan_Menaikan_Sampah_Ke_Truk_Dump_Sampah_Di_TPS_3_R_Bank_Samiun_Kebumen.jpg',
  ),
  PhotoCredit(
    'sampah_2.jpg',
    'Depo Sampah Di TPS 3 R Bank Samiun Kebumen',
    'SATELIT BM9',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Depo_Sampah_Di_TPS_3_R_Bank_Samiun_Kebumen.jpg',
  ),
  PhotoCredit(
    'kebun_1.jpg',
    'Hydroponic farming, an urban farming solution',
    'Maizal Chaniago',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Hydroponic_farming,_an_urban_farming_solution.jpg',
  ),
  PhotoCredit(
    'kebun_2.jpg',
    '"Agriculture -terrace farming"',
    'Maheshcm76',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:%22Agriculture_-terrace_farming%22.jpg',
  ),
  PhotoCredit(
    'konservasi_1.jpg',
    'Palawan, Tropical rainforest deep in Palawan wilderness',
    'Vyacheslav Argenberg',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Palawan,_Tropical_rainforest_deep_in_Palawan_wilderness.jpg',
  ),
  PhotoCredit(
    'konservasi_2.jpg',
    'Tropical rainforest, Koh Chang, Thailand',
    'Vyacheslav Argenberg',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Tropical_rainforest,_Koh_Chang,_Thailand.jpg',
  ),
  PhotoCredit(
    'edukasi_1.jpg',
    'Environmental education to learners in Namibia',
    'Miggan91',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Environmental_education_to_learners_in_Namibia.jpg',
  ),
  PhotoCredit(
    'edukasi_2.jpg',
    'Planting tree 2',
    'Fquasie',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Planting_tree_2.jpg',
  ),
  PhotoCredit(
    'alam_1.jpg',
    'Mangrove Reflection Wide Ashtamudi Kollam Kerala Mar22 A7C 01464',
    'Timothy A. Gonsalves',
    'CC BY-SA 4.0',
    'https://commons.wikimedia.org/wiki/File:Mangrove_Reflection_Wide_Ashtamudi_Kollam_Kerala_Mar22_A7C_01464.jpg',
  ),
  PhotoCredit(
    'alam_2.jpg',
    'Tropical rainforest 2, Koh Chang, Thailand',
    'Vyacheslav Argenberg',
    'CC BY 4.0',
    'https://commons.wikimedia.org/wiki/File:Tropical_rainforest_2,_Koh_Chang,_Thailand.jpg',
  ),
];
