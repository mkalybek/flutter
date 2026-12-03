String initialsOf(String name) =>
    name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join();
