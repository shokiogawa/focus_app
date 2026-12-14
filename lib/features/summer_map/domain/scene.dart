import 'package:material_ui/material_ui.dart';

class Scene {
  final String title, location, sound;
  final String imageAsset;
  final String? preferredBgmAsset;
  String get bgmAsset => imageAsset.replaceFirst('assets/images/', 'assets/audio/bgm/').replaceFirst('.webp', '.mp3');
  String get ambientAsset => imageAsset
      .replaceFirst('assets/images/', 'assets/audio/ambient/')
      .replaceFirst('.webp', '.m4a');
  String get videoAsset => imageAsset.replaceFirst('assets/images/', 'assets/videos/').replaceFirst('.webp', '.mp4');
  String get loopAsset => videoAsset.replaceFirst('assets/videos/', 'assets/videos/loops/');
  final IconData icon;
  final int hours;
  final bool paid;
  const Scene(this.title,this.location,this.sound,this.icon,{required this.imageAsset,this.preferredBgmAsset,this.hours=0,this.paid=false});
}
const scenes = [
  Scene('久しぶりの再会','無人駅','夏の風',Icons.train,imageAsset:'assets/images/station.webp'),
  Scene('懐かしい帰り道','田んぼのあぜ道','ひぐらし・そよ風',Icons.landscape,imageAsset:'assets/images/rice_fields.webp',hours:1),
  Scene('あの日の川辺','川辺','川のせせらぎ',Icons.water,imageAsset:'assets/images/river.webp',hours:3),
  Scene('何気ない午後','縁側','ひぐらし・木の葉・風鈴',Icons.home,imageAsset:'assets/images/veranda.webp',preferredBgmAsset:'assets/audio/bgm/somewhere_sunny.mp3',hours:5),
  Scene('二人の秘密基地','森の中','焚き火',Icons.forest,imageAsset:'assets/images/secret_base.webp',hours:8),
  Scene('夏休みの夜、自習','夜の勉強部屋','風の音・風鈴',Icons.nightlight,imageAsset:'assets/images/night_study.webp'),
  Scene('二人の勉強会','幼馴染と夜の勉強','夜の虫・風鈴',Icons.menu_book,imageAsset:'assets/images/study_together.webp',paid:true),
  Scene('夏祭りの夜','神社の夏祭り','祭りのざわめき・風鈴',Icons.celebration,imageAsset:'assets/images/summer_festival.webp',paid:true),
  Scene('二人で見た花火','河川敷','川の流れ・花火',Icons.auto_awesome,imageAsset:'assets/images/fireworks.webp',paid:true),
];

