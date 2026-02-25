import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shopping_list_10/data/categories.dart';
import 'package:shopping_list_10/models/category.dart';
import 'package:http/http.dart' as http;
import 'package:shopping_list_10/models/grocery_item.dart';

//********Go through part 229 --1-- and all after going through all normal 1 2 3 and get method(loadItems fn ) used in GroceryList

//--2--as keyword tells all the content that's provided by this package should be bundled into, you could say an object
//of this name here. So in this case, http, but this could be any name of your choice. This makes the interaction
//with this package bit easier(for accessing the methods and features which this package provides).

//--1-- In case of saveItem method, where we validate the form and get all the entered values. And at the moment,
// we're then moving back to the previous screen and we're passing the newly added data along. And this is
//absolutely something we can do, but at the moment, of course, the data would therefore, only be stored locally
//on the device. And actually, not even that. At the moment, it would only be stored in memory, to be honest. If
//you would wanna store it on the device, you would have to take some extra steps about which you will also learn
// a little bit later in an extra section. But at the moment, we would only store the data locally in memory. And
//this might be enough for some apps. But here we're going to practice working with HTTP and backends and we're
//going to send that data to a backend instead, to this Firebase backend here to be precise to make sure that
//it's getting stored there in this Firebase real-time database in this case here. So how can we do this? Well,
//first of all, we need to be able to send HTTP requests and this can be done with an extra package, which you
//can add to your Flutter project and that would be the HTTP package.

//some HTTP METHODS we use in firebase:
// Here in Firebase cases it's quite logical. And for example, sending a get request gets you data, sending a
//delete request deletes data, sending a POST request pushes new data to the server. So stores new data there. PUT
//would override existing data and PATCH would update parts of existing data.

class NewItem extends StatefulWidget {
  const NewItem({super.key});

  @override
  State<NewItem> createState() {
    return _NewItemState();
  }
}

class _NewItemState extends State<NewItem> {
  final _formKey =
      GlobalKey<
        FormState
      >(); //an object named _formKey is created for inbuilt constructor fn or class, GlobalKey.
  // Now the difference between a global key and for example a value key, which we used before in this course,
  //is that a global key here then also gives us easy access to the underlying widget to which it is connected.
  // And it ensures that if that build method here is executed again because we set some state for example, this
  // form widget is not rebuilt and instead keeps its internal state, which is very important because it's that
  // internal state with which will work in the end. It's for example that internal state that will tell Flutter
  //whether to show some validation errors on the screen or not. That's why such a global key should be created.
  // And in general when working with Flutter, you will almost always only need a global key for working with
  //forms, because you can then also use this global key to get access to that form.
  //And that is indeed what we'll do next.Before doing that though, I'll add a little state annotation here because
  //global key is actually a generic type and I want to tell Flutter that the widget or the object to which this
  //global key in the end will be connected, will be a form state object. That's in the end what this form widget
  //gives us under the hood. And this will simply give us some extra type checking and auto completion suggestions.
  //So we want to add this annotation(FormState) here inside angular brackets after GlobalKey.

  var _enteredName = "";
  var _enteredQuantity = 1;
  var _selectedCategory = categories[Categories.vegetables];
  var _isSending =
      false; //initially that's false here because when this widget is loaded for the first time, we're not sending any data yet.

  void _saveItem() async {
    //--9-- http request usually take some time to complete the process just like a few
    //miliseconds because for http, a request must be created, must be sent to the backend and the backend then must
    // handle that request. And after that, the backend needs to send back a success or failure response to the app.
    // For this response, we wanna wait. Well, the post method of this HTTP package actually returns some data.
    //It returns a future that eventually resolves to a response object. And it makes sense that post yields such
    // a future because we don't have a response instantly after executing the code, but instead, only once the
    //server is done with its work. That's why post gives us a future that will eventually give us access to the
    //response. So we are converting _saveItem to an async fn, by adding async keyword above. So it will allows to
    //await the response by adding await keyword infront of the method(here its post method below) that yields the
    //future because await is meant to be used on futures. So, by this, it will give u access to the response data
    //once it's there. So then we get our response in the response variable, and we will wait for this request and response
    // cycle to finish until we gets data in the response varaible below.

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!
          .save(); //while calling this fn, onSaved fn gets triggered below
      setState(() {
        _isSending = true;
      });
      final url = Uri.https(
        "flutter-prep-27c05-default-rtdb.firebaseio.com",
        "shopping-list.json",
      ); //--4--Uri offers many special constructors, for example an HTTPS constructor to
      //create a URL that points at a HTTPS backend. So at a server that uses the HTTPS protocol. And that's what
      // we need here because Firebase wants a request that's sent to HTTPS and then something. To get the entire url from firebase,
      //u can go to realtime database and paste that url from there to here. And here we have removed the starting https:// from the url
      //since it gets already added by the https constructor fn which we have used  here.
      //After adding the url, we need to add the path which is the one which is attatched to the end of url with /.
      //And we have give any name to the path. But in case of firebase, we should give .json after the path name.

      final response = await http.post(  
        //--3--while hovering the post method, we can see wht all parameters we can pass to hit the required backend.
        url,
        headers: {
          "Content-type":
              "application/json", //--5--This will help Firebase understand how the data we're sending to it will be formatted.(In this case its in json format).
        },

        body: json.encode(
          //--6--body defines the data that should be attached to the outgoing request. And here in
          //the end, it should be our GroceryItem here. But body wants data in the form of json format. So we need to
          //convert it to the json. For that dart has inbuilt json utility object under the convert sub package which
          //we imported above(import 'dart:convert';) for json object. And using json object, we can call encode method
          // which simply encodes the data to use this json format.
          {
            "name":
                _enteredName, //--7--encode needs an object that can easily be converted. And here a map is a great choice because json encode knows how to convert maps to json. Inside map, keys should be always string.
            "quantity": _enteredQuantity,
            "category": _selectedCategory!
                .title, //--8--here we have specifically given title because _selectedCategory is an object and encoding might fail. Also we dont need to send id because firebase already generate unique id for us, which is pretty convinient.
          },
        ),
      );

      print(
        response.statusCode,
      ); //--10--the response has a couple of properties in which statusCode tells whether the requests got succeeded or not.
      print(
        response.body,
      ); //--11--also response has another property called body with some response data that might have been attached
      //to the response sent back by the server. And it always depends on the backend and your server which exact
      // data is stored in that body and how its formatted. In case of firebase, we will get json data as the
      //response and its format will be like this: {"name":"-OdDBPYjmBMJ66fxnVkq"} (Refer firebase rest api docs
      //for more)

      final Map<String, dynamic> resData = json.decode(
        response.body,
      ); //--part 229--1-- here we are getting a Map while decoding which is the id genreted from firebasse as u know.

      if (!context.mounted) {
        return;
      }
      //--12-- 🧩 First — what is context.mounted?
      // Every widget in Flutter has something called a BuildContext — that’s what context is.
      // When a widget is shown on screen, it’s mounted to the widget tree.
      // When you leave that screen (or it’s destroyed), it becomes unmounted — Flutter removes it.
      // So:
      // context.mounted == true   → the widget is still on screen
      // context.mounted == false  → the widget was removed

      // ⚙️ Now — what happens in your code
      // You have:
      // final response = await http.post(url, ...);
      // That line takes time (maybe half a second).
      // While Flutter is waiting, the user might press “back” or navigate to another screen.
      // That means: your widget is now gone (not on screen anymore).
      // Then your code continues and tries to run this:
      // Navigator.of(context).pop();
      // But now the context you’re using belongs to a screen that doesn’t exist anymore —
      // so Flutter throws an error ❌.

      // ✅ The fix — what's this line does
      // if (!context.mounted) {
      //   return;
      // }
      // This means:
      // “If my widget is no longer on screen, just stop the function right here — don’t do anything else.”
      // It’s a safety check.
      // It makes sure you don’t try to update or navigate with a widget that was already closed.

      //🧠 Imagine this:
      // 1. You tap “Add item”.
      // 2. Flutter sends the HTTP request.
      // 3. Before it finishes, you hit the back button manually.
      // 4. Your widget disappears.
      // 5. The HTTP response comes back — now your _saveItem() continues.
      // 6. If it tried to Navigator.pop() again, it would crash.
      // 7. That’s why you check if (!context.mounted) return; → stop there safely.
      Navigator.of(context).pop(
        GroceryItem(
          //--part 229--2--before part 229, inside this pop, nothing was there and fetching the newly added data through get request response in grocery list. Actually its not needed. THis appproach just by adding the direct datas typed by the user and taking only the id from firebase generated post response reduces the irrelevant get request calling in grocerty list dart file.
          category:
              _selectedCategory!, //these daata are taken  directly from the usual data typed by the user while adding the new item and not from any http request response.
          id: resData["name"], //generated id from firebase
          name: _enteredName,
          quantity: _enteredQuantity,
        ),
      );

      print(_enteredName);
      print(_enteredQuantity);
      print(_selectedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add a new item")),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key:
              _formKey, //here this is a diffrnt kind of key compared to usual uniquely identifying kwys we learned before
          child: Column(
            children: [
              TextFormField(
                //instead textfield, we use textformfield because this is a widget that integrates with that form widget and this set of features provided by Form. ANd we have other form related widgets like this.
                maxLength: 50,
                decoration: const InputDecoration(label: Text("Name")),
                validator: (value) {
                  //value is the text or whtever we type into this TextFormField
                  if (value == null ||
                      value.isEmpty ||
                      value.trim().length == 1 ||
                      value.trim().length > 50) {
                    //if lenght of the value is one also, we should not allow that
                    return "Must be between 1 and 50 characters.";
                  }
                  return null; //since if the value is a valid value typed by the user, there is no need of returning any error messages. In that case we are returning null value.
                },
                onSaved: (newValue) {
                  _enteredName = newValue!;
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    //since textformfield is unconstrained horizontally
                    child: TextFormField(
                      decoration: InputDecoration(label: Text("Quantity")),
                      initialValue: _enteredQuantity.toString(),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        //value is the text or whtever we type into this TextFormField
                        if (value == null ||
                            value.isEmpty ||
                            int.tryParse(value) ==
                                null || //eg: print(int.tryParse('1f')); // null
                            int.tryParse(value)! <= 0) {
                          return "Must be a valid positive number";
                        }
                        return null; //since if the value is a valid value typed by the user, there is no need of returning any error messages. In that case we are returning null value.
                      },
                      onSaved: (newValue) {
                        _enteredQuantity = int.parse(newValue!);
                        /*🔹 What int.parse() does

int.parse() is a Dart built-in method that converts a String into an int (integer).
Example:
int number = int.parse("42"); // number = 42
If you pass something that’s not a valid integer string, like "abc", it will throw an exception — that’s why your validator above first checks:
int.tryParse(value) == null
That line ensures the entered value can safely be converted to an integer before you reach int.parse().

🔹 Why it’s used here

In a TextFormField, all input from the user comes in as text, even if the field is numeric.
So:
When a user types “10” in the quantity box → Flutter sends "10" (a String)
But your Dart variable _enteredQuantity is an int, not a String
Therefore, before assigning the user input to _enteredQuantity, you need to convert the string "10" to the integer 10.
That’s exactly what this line does:
_enteredQuantity = int.parse(newValue!);

🔹 Why the ! is used

The exclamation mark (!) means:
“I’m sure this value is not null, so treat it as non-null.”
onSaved gives you a nullable string (String? newValue), so newValue! asserts that it’s definitely not null at that point (and your validator ensures that). */
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    //since DropdownButtonFormField is also unconstrained horizontally
                    child: DropdownButtonFormField(
                      value: _selectedCategory,
                      items: [
                        for (final category
                            in categories
                                .entries) //categoris is a Map and it should be converted to list since inside items needs a list of items. To convert to list of items, we use entries here. entries gives you an Iterable, which in the end contains all your map key value pairs as items in that Iterable, so in that list(here) in the end.
                          DropdownMenuItem(
                            value: category
                                .value, //here, my value should be the overall category value object, which is that object with the color and title property.
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  color: category.value.color,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  category.value.title,
                                ), //here from categories.entries, we'll have a key and a value
                                //property. Because again, we're operating on those entry items yielded by the entries
                                //method in this list of entries. Now, every entry item will have a key value that in the
                                //end gives us the key we had for that item in the map and the value, which as you might
                                //guess, is the value for that key in the map. And here I'm interested in the value and
                                //that they are the title.
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory =
                              value; //here we are already assigning  the updated value to _selectedCategry so no need to use onSaved for dropdown case here like for other form fields
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSending
                        ? null //In flutter, fns are just values. So we can create them like any other value. So when _isSending is true, to disable the button, we are assigning null to this fn.
                        : () {
                            _formKey.currentState!.reset();
                          },
                    child: Text("Reset"),
                  ),
                  ElevatedButton(
                    onPressed: _isSending? null: _saveItem,
                    child:_isSending? const SizedBox(height:16, width:16, child:CircularProgressIndicator()):const Text("Add item"))
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


//--13-- In firebase, under realtime database, under rules, i have converted the values to true as below and the explanation is given below:

// {
//   "rules": {
//     ".read": true,   // 2025-12-3
//     ".write": true   // 2025-12-3
//   }
// }


// ✅ What this means:
// You’ve made your database publicly readable and writable — any client or app can read/write data without authentication until you manually change these rules again. This is fine temporarily for testing or development, especially while connecting Flutter to Firebase.

// ⚠️ Be careful:
// If you deploy this configuration in production, anyone on the internet can modify or delete your data.
// Once your app works correctly, you should switch to more secure rules like this:

// {
//   "rules": {
//     ".read": "auth != null",
//     ".write": "auth != null"
//   }
// }

// That version allows read/write only for authenticated users (those who log in via Firebase Auth).