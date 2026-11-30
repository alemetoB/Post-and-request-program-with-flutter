
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Request App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ApiHomePage(),
    );
  }
}

class ApiHomePage extends StatefulWidget {
  const ApiHomePage({super.key});

  @override
  State<ApiHomePage> createState() => _ApiHomePageState();
}

class _ApiHomePageState extends State<ApiHomePage> {
  List<dynamic> posts = [];

  bool isLoading = false;
  String getMessage = 'Press the button to fetch posts.';

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController bodyController =
      TextEditingController();

  String postMessage = 'Your POST response will appear here.';

  // GET REQUEST
  Future<void> fetchPosts() async {
    setState(() {
      isLoading = true;
      getMessage = 'Loading posts...';
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://jsonplaceholder.typicode.com/posts',
        ),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          posts = data.take(10).toList();
          getMessage = 'Successfully fetched ${posts.length} posts!';
        });
      } else {
        setState(() {
          getMessage =
              'Request failed: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        getMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // POST REQUEST
  Future<void> createPost() async {
    if (titleController.text.trim().isEmpty ||
        bodyController.text.trim().isEmpty) {
      setState(() {
        postMessage = 'Please enter both title and body.';
      });
      return;
    }

    setState(() {
      postMessage = 'Sending data...';
    });

    try {
      final response = await http.post(
        Uri.parse(
          'https://jsonplaceholder.typicode.com/posts',
        ),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'title': titleController.text.trim(),
          'body': bodyController.text.trim(),
          'userId': 1,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 201) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        setState(() {
          postMessage =
              'POST SUCCESSFUL!\n\n'
              'ID: ${data['id']}\n'
              'Title: ${data['title']}\n'
              'Body: ${data['body']}';
        });

        titleController.clear();
        bodyController.clear();
      } else {
        setState(() {
          postMessage =
              'POST failed: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        postMessage = 'Error: $e';
      });
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flutter GET & POST Requests',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // GET REQUEST SECTION
            const Text(
              '1. GET REQUEST',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Fetch posts from the online API.',
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: isLoading ? null : fetchPosts,
              child: const Text('Fetch Posts'),
            ),

            const SizedBox(height: 10),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            Text(
              getMessage,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 10),

            ...posts.map((post) {
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${post['id']}'),
                  ),
                  title: Text(
                    post['title'],
                  ),
                  subtitle: Text(
                    post['body'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }),

            const Divider(height: 35),

            // POST REQUEST SECTION
            const Text(
              '2. POST REQUEST',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Enter information and send it to the API.',
            ),

            const SizedBox(height: 15),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Post Title',
                hintText: 'Enter your post title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: bodyController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Post Body',
                hintText: 'Enter your post content',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: createPost,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              child: const Text('Send POST Request'),
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                postMessage,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
