import 'package:material_ui/material_ui.dart';

class Scene {
  final String title, location, sound;
  final String imageAsset;
  String get bgmAsset => imageAsset.replaceFirst('assets/images/', 'assets/audio/bgm/').replaceFirst('.webp', '.mp3');
  String get videoAsset => imageAsset.replaceFirst('assets/images/', 'assets/videos/').replaceFirst('.webp', '.mp4');
  final IconData icon;
  final int hours;
  final bool paid;
  const Scene(this.title,this.location,this.sound,this.icon,{required this.imageAsset,this.hours=0,this.paid=false});
}
const scenes = [
  Scene('久しぶりの再会','無人駅','セミ・夏の風',Icons.train,imageAsset:'assets/images/station.webp'),
  Scene('懐かしい帰り道','田んぼのあぜ道','稲穂・そよ風',Icons.landscape,imageAsset:'assets/images/rice_fields.webp',hours:1),
  Scene('あの日の川辺','川辺','川のせせらぎ',Icons.water,imageAsset:'assets/images/river.webp',hours:3),
  Scene('何気ない午後','縁側','風鈴・セミ',Icons.home,imageAsset:'assets/images/veranda.webp',hours:5),
  Scene('二人の秘密基地','森の中','木の葉・鳥の声',Icons.forest,imageAsset:'assets/images/secret_base.webp',hours:8),
  Scene('夏休みの夜、自習','夜の勉強部屋','ページをめくる音・扇風機',Icons.nightlight,imageAsset:'assets/images/night_study.webp'),
  Scene('二人の勉強会','幼馴染と夜の勉強','鉛筆・夜の虫',Icons.menu_book,imageAsset:'assets/images/study_together.webp',paid:true),
  Scene('夏祭りの夜','神社の夏祭り','祭囃子',Icons.celebration,imageAsset:'assets/images/summer_festival.webp',paid:true),
  Scene('二人で見た花火','河川敷','花火・夜の風',Icons.auto_awesome,imageAsset:'assets/images/fireworks.webp',paid:true),
];

