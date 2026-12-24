// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

void main() => runApp(const LearnerlyApp());
const brand = Color(0xFF5B35E8);
const sampleVideo = 'YE7VzlLtp-4';

class Lesson {
  const Lesson(this.id, this.title, this.videoId, this.duration, {this.description = ''});
  final String id, title, videoId, duration, description;
}
class Course {
  const Course(this.id, this.title, this.subtitle, this.category, this.level, this.color, this.lessons, {this.attribution = ''});
  final String id, title, subtitle, category, level, attribution;
  final Color color;
  final List<Lesson> lessons;
}
const courses = <Course>[
  Course('ai', 'Generative AI Foundations', 'Understand modern AI and where to use it.', 'Artificial Intelligence', 'Beginner', Color(0xFF6650E8), [
    Lesson('ai-1', 'Welcome to the course', sampleVideo, '10 min', description: 'Sample video: Big Buck Bunny by the Blender Foundation, licensed under CC BY 3.0.'),
    Lesson('ai-2', 'Understanding the video player', 'M7lc1UVf-VE', '8 min'),
    Lesson('ai-3', 'Your learning checklist', 'aqz-KE-bpKQ', '6 min'),
  ], attribution: 'Big Buck Bunny © Blender Foundation, CC BY 3.0. www.bigbuckbunny.org'),
  Course('java', 'Java & Microservices', 'Build reliable services and distributed systems.', 'Software Development', 'Intermediate', Color(0xFF147D9B), [
    Lesson('java-1', 'Microservices introduction', 'M7lc1UVf-VE', '12 min'),
    Lesson('java-2', 'Service boundaries', 'aqz-KE-bpKQ', '15 min'),
  ]),
  Course('aws', 'AWS Cloud Essentials', 'Learn cloud concepts and architecture basics.', 'Cloud & DevOps', 'Beginner', Color(0xFFE58A24), [
    Lesson('aws-1', 'Cloud computing basics', sampleVideo, '11 min'),
    Lesson('aws-2', 'Building blocks of AWS', 'M7lc1UVf-VE', '14 min'),
  ]),
  Course('python', 'Python for Data Work', 'Start working with data using Python.', 'Data Science', 'Beginner', Color(0xFF16866C), [
    Lesson('py-1', 'Python learning starter', 'aqz-KE-bpKQ', '9 min'),
    Lesson('py-2', 'Working with data', 'M7lc1UVf-VE', '13 min'),
  ]),
];

class ProgressStore {
  Database? _db;
  Future<void> open() async {
    final path = p.join(await getDatabasesPath(), 'learnerly.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE lesson_progress (lesson_id TEXT PRIMARY KEY, completed INTEGER NOT NULL, updated_at TEXT NOT NULL)');
    });
  }
  Future<Set<String>> completed() async {
    final rows = await _db!.query('lesson_progress', columns: ['lesson_id'], where: 'completed = 1');
    return rows.map((row) => row['lesson_id'] as String).toSet();
  }
  Future<void> markComplete(String id) async => _db!.insert('lesson_progress', {'lesson_id':id,'completed':1,'updated_at':DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.replace);
  Future<void> close() async => _db?.close();
}

class LearnerlyApp extends StatefulWidget {
  const LearnerlyApp({super.key});
  @override State<LearnerlyApp> createState() => _LearnerlyAppState();
}
class _LearnerlyAppState extends State<LearnerlyApp> {
  final store = ProgressStore();
  Set<String> done = {};
  bool ready = false;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { await store.open(); done = await store.completed(); } catch (e) { debugPrint('Database init failed: $e'); }
    if (mounted) setState(() => ready = true);
  }
  Future<void> complete(String id) async {
    await store.markComplete(id);
    done = await store.completed();
    if (mounted) setState(() {});
  }
  @override void dispose() { store.close(); super.dispose(); }
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'Learnerly', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:brand), scaffoldBackgroundColor:const Color(0xFFF8F7FC), appBarTheme:const AppBarTheme(backgroundColor:Color(0xFFF8F7FC),surfaceTintColor:Colors.transparent), cardTheme:CardThemeData(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)))),
    home: ready ? MainShell(store:store,done:done,onComplete:complete) : const Scaffold(body:Center(child:CircularProgressIndicator())),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key,required this.store,required this.done,required this.onComplete});
  final ProgressStore store; final Set<String> done; final Future<void> Function(String) onComplete;
  @override State<MainShell> createState()=>_MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab=0;
  @override Widget build(BuildContext context) {
    final pages = [
      HomeScreen(store:widget.store,done:widget.done,onComplete:widget.onComplete,onExplore:()=>setState(()=>tab=1)),
      ExploreScreen(store:widget.store,done:widget.done,onComplete:widget.onComplete),
      MyLearningScreen(store:widget.store,done:widget.done,onComplete:widget.onComplete),
      const ProfileScreen(),
    ];
    return Scaffold(body:SafeArea(child:IndexedStack(index:tab,children:pages)),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),
      NavigationDestination(icon:Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore),label:'Explore'),
      NavigationDestination(icon:Icon(Icons.menu_book_outlined),selectedIcon:Icon(Icons.menu_book),label:'My learning'),
      NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Profile'),
    ]));
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key,required this.store,required this.done,required this.onComplete,required this.onExplore});
  final ProgressStore store; final Set<String> done; final Future<void> Function(String) onComplete; final VoidCallback onExplore;
  @override Widget build(BuildContext context) {
    final course=courses.first;
    final lesson=course.lessons.firstWhere((l)=>!done.contains(l.id),orElse:()=>course.lessons.first);
    return ListView(padding:const EdgeInsets.fromLTRB(20,18,20,28),children:[
      const Row(children:[Icon(Icons.menu_book_rounded,color:brand,size:32),SizedBox(width:9),Text('Learnerly',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800)),Spacer(),CircleAvatar(backgroundColor:Color(0xFFEAE5FF),child:Icon(Icons.person,color:brand))]),
      const SizedBox(height:28),const Text('Hello, learner 👋',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800)),
      const SizedBox(height:5),Text('Continue your learning journey',style:TextStyle(color:Colors.grey.shade700)),
      const SizedBox(height:22),
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF5634D9),Color(0xFF9367F5)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('PICK UP WHERE YOU LEFT OFF',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1)),
        const SizedBox(height:10),Text(course.title,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.bold)),
        const SizedBox(height:5),Text(done.intersection(course.lessons.map((l)=>l.id).toSet()).length.toString()+' of '+course.lessons.length.toString()+' lessons completed',style:const TextStyle(color:Colors.white70)),
        const SizedBox(height:16),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:brand),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonPlayerScreen(course:course,lesson:lesson,onComplete:onComplete))),icon:const Icon(Icons.play_arrow),label:const Text('Continue learning')),
      ])),
      const SizedBox(height:26),SectionHeading('Explore categories','See all',onExplore),
      const SizedBox(height:10),Wrap(spacing:8,runSpacing:8,children:['AI & Machine Learning','Software','Cloud','Data'].map((s)=>Chip(avatar:const Icon(Icons.auto_awesome,size:16,color:brand),label:Text(s),backgroundColor:Colors.white,side:BorderSide.none)).toList()),
      const SizedBox(height:24),SectionHeading('Recommended courses','View all',onExplore),const SizedBox(height:10),
      ...courses.map((c)=>CourseTile(course:c,done:done,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseDetailsScreen(course:c,done:done,onComplete:onComplete))))),
    ]);
  }
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key,required this.store,required this.done,required this.onComplete});
  final ProgressStore store; final Set<String> done; final Future<void> Function(String) onComplete;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Explore courses',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),
    const SizedBox(height:6),Text('Find your next skill to build.',style:TextStyle(color:Colors.grey.shade700)),
    const SizedBox(height:18),TextField(decoration:InputDecoration(hintText:'Search courses',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none))),
    const SizedBox(height:18),...courses.map((c)=>CourseTile(course:c,done:done,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseDetailsScreen(course:c,done:done,onComplete:onComplete))))),
  ]);
}

class CourseTile extends StatelessWidget {
  const CourseTile({super.key,required this.course,required this.done,required this.onTap});
  final Course course; final Set<String> done; final VoidCallback onTap;
  @override Widget build(BuildContext context) {
    final count=course.lessons.where((l)=>done.contains(l.id)).length;
    return Card(margin:const EdgeInsets.only(bottom:12),child:InkWell(borderRadius:BorderRadius.circular(18),onTap:onTap,child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[
      Container(width:72,height:72,decoration:BoxDecoration(color:course.color.withValues(alpha:.12),borderRadius:BorderRadius.circular(15)),child:Icon(Icons.school_rounded,color:course.color,size:34)),
      const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(course.category.toUpperCase(),style:TextStyle(fontSize:10,color:course.color,fontWeight:FontWeight.bold)),
        const SizedBox(height:4),Text(course.title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15)),
        const SizedBox(height:4),Text(course.lessons.length.toString()+' lessons • '+course.level,style:TextStyle(color:Colors.grey.shade600,fontSize:12)),
        const SizedBox(height:8),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:count/course.lessons.length,minHeight:5,backgroundColor:const Color(0xFFEAE8F1),color:course.color)),
      ])),const Icon(Icons.chevron_right,color:Colors.grey),
    ]))));
  }
}

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key,required this.course,required this.done,required this.onComplete});
  final Course course; final Set<String> done; final Future<void> Function(String) onComplete;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Course details')),body:ListView(padding:const EdgeInsets.all(20),children:[
    Container(height:145,decoration:BoxDecoration(color:course.color,borderRadius:BorderRadius.circular(22)),child:const Center(child:Icon(Icons.play_circle_fill,color:Colors.white,size:70))),
    const SizedBox(height:18),Text(course.category,style:TextStyle(color:course.color,fontWeight:FontWeight.bold)),
    const SizedBox(height:6),Text(course.title,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),
    const SizedBox(height:8),Text(course.subtitle,style:TextStyle(color:Colors.grey.shade700,height:1.4)),
    const SizedBox(height:20),Text('Course content',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:8),
    ...course.lessons.asMap().entries.map((e){final l=e.value;final isDone=done.contains(l.id);return Card(child:ListTile(leading:CircleAvatar(backgroundColor:isDone?Colors.green.shade50:course.color.withValues(alpha:.12),child:Icon(isDone?Icons.check:Icons.play_arrow,color:isDone?Colors.green:course.color)),title:Text(l.title,style:const TextStyle(fontWeight:FontWeight.w600)),subtitle:Text('Lesson '+(e.key+1).toString()+' • '+l.duration),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonPlayerScreen(course:course,lesson:l,onComplete:onComplete)))));}),
    if(course.attribution.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(course.attribution,style:TextStyle(color:Colors.grey.shade600,fontSize:11))),
  ]));
}

class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({super.key,required this.course,required this.lesson,required this.onComplete});
  final Course course; final Lesson lesson; final Future<void> Function(String) onComplete;
  @override State<LessonPlayerScreen> createState()=>_LessonPlayerScreenState();
}
class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  late final YoutubePlayerController controller;
  bool marked=false;
  @override void initState(){super.initState();controller=YoutubePlayerController.fromVideoId(videoId:widget.lesson.videoId,autoPlay:false,params:const YoutubePlayerParams(showControls:true,showFullscreenButton:true,strictRelatedVideos:true));}
  @override void dispose(){controller.close();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Now learning')),body:ListView(children:[
    YoutubePlayer(controller:controller,aspectRatio:16/9),
    Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(widget.course.title,style:const TextStyle(color:brand,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Text(widget.lesson.title,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800)),
      const SizedBox(height:8),Text(widget.lesson.description.isEmpty?'Watch the lesson, then mark it complete to update your progress.':widget.lesson.description,style:TextStyle(color:Colors.grey.shade700,height:1.45)),
      const SizedBox(height:18),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:marked?null:()async{await widget.onComplete(widget.lesson.id);if(mounted)setState(()=>marked=true);},icon:Icon(marked?Icons.check:Icons.check_circle_outline),label:Text(marked?'Lesson completed':'Mark lesson complete'))),
      const SizedBox(height:24),const Text('Up next in this course',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
      ...widget.course.lessons.where((l)=>l.id!=widget.lesson.id).map((l)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.play_circle_outline,color:brand),title:Text(l.title),subtitle:Text(l.duration),onTap:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>LessonPlayerScreen(course:widget.course,lesson:l,onComplete:widget.onComplete))))),
      const SizedBox(height:12),Text('Playback is provided by YouTube. Availability, ads and embedding permissions are controlled by YouTube and each video owner.',style:TextStyle(color:Colors.grey.shade600,fontSize:11)),
    ]))
  ]));
}

class MyLearningScreen extends StatelessWidget {
  const MyLearningScreen({super.key,required this.store,required this.done,required this.onComplete});
  final ProgressStore store; final Set<String> done; final Future<void> Function(String) onComplete;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const Text('My learning',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),
    const SizedBox(height:6),Text(done.length.toString()+' lessons completed',style:TextStyle(color:Colors.grey.shade700)),
    const SizedBox(height:18),...courses.map((c)=>CourseTile(course:c,done:done,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseDetailsScreen(course:c,done:done,onComplete:onComplete))))),
  ]);
}
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Your profile',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),
    const SizedBox(height:24),const CircleAvatar(radius:38,backgroundColor:Color(0xFFEAE5FF),child:Icon(Icons.person,size:40,color:brand)),
    const SizedBox(height:12),const Center(child:Text('Guest learner',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold))),
    const Center(child:Text('Progress is saved on this device.',style:TextStyle(color:Colors.grey))),
    const SizedBox(height:24),const Card(child:ListTile(leading:Icon(Icons.lock_outline),title:Text('Account'),subtitle:Text('Sign-in can be connected when a backend is ready.'))),
    const Card(child:ListTile(leading:Icon(Icons.storage_outlined),title:Text('Local storage'),subtitle:Text('SQLite stores lesson completion locally.'))),
  ]);
}
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title,this.action,this.onTap,{super.key});
  final String title,action; final VoidCallback onTap;
  @override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold))),TextButton(onPressed:onTap,child:Text(action))]);
}
