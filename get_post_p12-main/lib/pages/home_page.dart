import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];
  bool isLoading = false;
  bool isEdit = false;
  int? selectedId;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiService.getMahasiswa();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> tambahData() async {
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIM dan Nama tidak boleh kosong')),
      );
      return;
    }

    if (isEdit) {
      bool success = await ApiService.updateMahasiswa(
        id: selectedId!,
        nim: nimController.text,
        nama: namaController.text,
      );

      if (success) {
        setState(() {
          isEdit = false;
          selectedId = null;
        });
        nimController.clear();
        namaController.clear();
        getData();
        // pesan
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Data berhasil diupdate')));
      }
      return;
    }
    // TAMBAH DATA
    bool success = await ApiService.tambahMahasiswa(
      nimController.text,
      namaController.text,
    );

    if (success) {
      nimController.clear(); // kosongkan form nama
      namaController.clear(); // kosongkan form nim

      getData(); // refresh data setelah tambah

      //PESAN
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan data')));
    }
  }

  //Delete Data
  Future<void> hapusData(int id) async {
    bool success = await ApiService.deleteMahasiswa(id);

    if (success) {
      getData(); // refresh data setelah hapus

      //PESAN
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menghapus data')));
    }
  }

  // alert dialog untuk hapus data
  void konfirmasiHapus(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Konfirmasi Hapus"),
          content: const Text("Apakah anda yakin ingin menghapus data ini?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // tutup dialog
              },
              child: const Text("Batal"),
            ),

            ElevatedButton(
              onPressed: () {
                hapusData(id); // panggil fungsi hapus data
                Navigator.of(context).pop(); // tutup dialog
              },
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );
  }

  void editData(Mahasiswa data) {
    setState(() {
      isEdit = true;
      selectedId = data.id;
    });

    nimController.text = data.nim;
    namaController.text = data.nama;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('REST API FLUTTER')),

      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // input nim
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              // Input nama
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              // Button Simpan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: tambahData,
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ),

              const SizedBox(height: 20),
              //LIST
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];
                          // tampilan card

                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')),
                              title: Text(data.nama),
                              subtitle: Text(data.nim),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {

                                      editData(data);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () {
                                      konfirmasiHapus(data.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
