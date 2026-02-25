# 🛒 Shopping List Backend

A clean, backend-connected Flutter grocery app demonstrating form-driven item creation,  
Firebase Realtime Database integration via REST APIs, and reliable reactive UI states.

The project uses **HTTP + Firebase Realtime Database** for persistent CRUD operations,  
keeping grocery items synced between local UI state and backend data.

---

## ✨ Features

- 🔄 Load grocery items from Firebase on app startup  
- ➕ Add new grocery items with a validated form  
- 🏷️ Assign categories with color indicators (Vegetables, Fruit, Meat, Dairy, etc.)  
- 🔢 Capture item quantity with numeric validation  
- ☁️ Persist newly added items to Firebase using `POST`  
- 🗑️ Remove items with swipe-to-delete (`Dismissible`)  
- ⚡ Optimistic delete updates with rollback on backend failure  
- ⏳ Clear loading state with `CircularProgressIndicator`  
- 🚫 Dedicated empty-state and error-state rendering  
- 🌙 Dark themed Material 3 UI  

---

## 🧠 Architecture & Design Decisions

- **🗂️ Stateful UI with explicit state buckets**
  - `_groceryItems` holds the current in-memory list  
  - `_isLoading` controls startup/loading visuals  
  - `_error` stores recoverable fetch error messages for UI display  

- **⚙️ Async-first data bootstrap**
  - `initState()` triggers `_loadItems()` once per screen lifecycle  
  - `http.get` fetches list data from Firebase REST endpoint  
  - Backend response is decoded and mapped to strongly typed `GroceryItem` models  

- **🌐 Backend CRUD via REST**
  - `GET /shopping-list.json` to fetch all items  
  - `POST /shopping-list.json` to create items and receive generated IDs  
  - `DELETE /shopping-list/{id}.json` to remove specific entries  

- **🚀 Optimistic deletion with failure recovery**
  - Items are removed from UI immediately for responsiveness  
  - On failed delete response (`statusCode >= 400`), item is restored at original index  

- **📝 Form-driven item creation flow**
  - `GlobalKey<FormState>` controls validation and save lifecycle  
  - Name and quantity fields enforce input constraints before submission  
  - Category is selected via `DropdownButtonFormField`  
  - `_isSending` prevents duplicate submissions and shows inline progress  

- **🔁 Route result pattern for instant local updates**
  - `NewItem` screen returns created `GroceryItem` via `Navigator.pop`  
  - Parent list appends returned item immediately without refetching all data  

---

## 🛠️ Tech Stack

- 📱 Flutter (Material 3)  
- 🎯 Dart  
- 🌐 `http` package (REST communication)  
- 🔥 Firebase Realtime Database (backend)  

---

## 🖼️ Screenshots

| Home Screen | Add Item Screen (Form) | Add Item Screen (Category + Submit) |
|---|---|---|
| ![](screenshots/home_screen.jpg) | ![](screenshots/add_items_screen_1.jpg) | ![](screenshots/add_items_screen_2.jpg) |

---

## 🎯 Key Takeaways

- REST-based backend integration in Flutter can stay simple and clean with typed models  
- Combining loading, empty, data, and error states improves UX reliability  
- Optimistic updates make destructive actions feel instant while preserving correctness  
- Returning route results is an effective pattern for post-create UI updates  
- Form validation + guarded async submission prevents common input and UX issues  

---

## 🚧 Possible Enhancements

- ✏️ Add item editing and quantity update support (`PATCH`/`PUT`)  
- 🔄 Add pull-to-refresh and retry actions for failed network states  
- ⚙️ Move Firebase URL/config to environment-based configuration  
- 🔐 Secure Firebase rules with authenticated access (`auth != null`)  
- 💾 Add local caching/offline support (Hive/Isar/SQLite)  
- 🧪 Add unit/widget tests for fetch, add, delete, and validation flows  

---

## 👨‍💻 Author

**GOKUL HARI**  
Software Engineer