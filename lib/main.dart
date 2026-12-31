import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'ToDo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var collection;
  var box;
  var data =[];

  var update_id = null;
  var update_title;

  TextEditingController controller_title = TextEditingController();

  @override
  void initState() {
    super.initState();
    on_read();
    // Add any initialization code here
  }

  Future<void> on_read()async{
    collection = await BoxCollection.open("db", {"data"});
    box = await collection.openBox("data");
    data = await box.get("tasks") ?? [];
    setState(() {});

  }

  // void onAdd() {
  //   data.add({
  //     "id": DateTime.now().millisecondsSinceEpoch.toString(),
  //     "title": "New Task",
  //   });
  //   box.put("tasks", data);
  //   setState(() {});
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("ToDo"),
      ),
      body: ListView(
        children: [
          for (var d in data)
          Row(
            children: [
              if(update_id != d["id"])...[
                Text(d["title"] ?? "", style: TextStyle(fontSize: 20)),
                //
                Spacer(),
                IconButton(
                  onPressed: () => on_update(d["id"]),
                  icon: Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => on_delete(d["id"]),
                  icon: Icon(Icons.delete),
                ),
               ] else ...{
                Expanded(
                  child: TextField(
                    controller: controller_title,
                  ),
                ),
                IconButton(
                  onPressed: on_close,
                  icon: Icon(Icons.close),
                ),
                IconButton(
                  onPressed: on_save,
                  icon: Icon(Icons.save),
                ),
              },
              SizedBox(width: 20),
            ],)
        ]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: on_create,
        child: Icon(Icons.add), 
      ),
       // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
  Future<void> on_create() async {
    data.add({
      "id": DateTime.now().millisecondsSinceEpoch,
      "title": "New ${DateTime.now().millisecondsSinceEpoch}",
    });
    box.put("tasks", data);
    setState(() {});
  }
  Future<void> on_delete(id) async{
    data.removeWhere((e) => e["id"] == id);
    box.put("tasks", data);
    setState(() {});
    }
  void on_update(id){
    print(id);
    update_id = id;
    update_title = data.where((e) => e["id"] == id).first["title"];
    controller_title?.text = update_title;
    setState((){});
  }
  void on_close(){
    update_id = null;
    setState(() {});
  }
  Future<void> on_save() async {
    update_title = controller_title?.text;
    data.where((e) => e["id"] == update_id).first["title"] = update_title;
    await box.put("tasks", data);
    update_id = null;
    setState(() {});
  }
}
