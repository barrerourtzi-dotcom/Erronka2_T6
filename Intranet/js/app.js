    document.addEventListener("DOMContentLoaded", function (event) {

        if (document.getElementById('btnLogin')) {
            document.getElementById('btnLogin').addEventListener('click', login);
        }

        if (document.getElementById('idContainerGet')) {
            var user = JSON.parse(sessionStorage.getItem('user'));
            if (!user) {
                window.location.href = "index.html";
                return;
            }

            document.getElementById('userInfo').innerHTML = "Erabiltzailea: " + user.izena_abizenak + " (" + user.rola + ")";

            getAll(); // hau exekutatuko da web-orria kargatu bezain laster

            document.getElementById('btnInsert').addEventListener('click', insert);
            document.getElementById('btnLogout').addEventListener('click', logout);
        }
    });

    function login() {
        var username = document.getElementById('inUser').value;
        var password = document.getElementById('inPass').value;

        var paramData = {
            'username': username,
            'password': password
        };

        $.ajax({
            url: "./PHP/login/index.php",
            type: 'POST',
            dataType: 'json',
            data: { param: JSON.stringify(paramData) },
            success: function (response) {
                if (response.msg == "success") {
                    sessionStorage.setItem('user', JSON.stringify(response.data));
                    window.location.href = "home.html";
                } else {
                    alert(response.msg);
                }
            },
            error: function (xhr) {
                alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
            }
        });
    }

    function logout() {
        sessionStorage.removeItem('user');
        window.location.href = "index.html";
    }

    function getAll() {
        $.ajax({
            url: "./PHP/getAll/index.php",
            dataType: 'json',
            success: function (response) {
                if (response.msg == "error") {
                    alert(response.msg);
                } else {
                    document.getElementById('idContainerGet').innerHTML = "<ul id='idComments' class='list-group mb-4'></ul>";
                    for (var i = 0; i < response.data.length; i++) {
                        document.getElementById('idComments').innerHTML +=
                            "<li class='list-group-item d-flex justify-content-between align-items-center'>" +
                                "<div>" +
                                    "<strong>" + response.data[i].izenburua + "</strong> - <small class='text-muted'>" + response.data[i].izena_abizenak + " (" + response.data[i].argitaratze_data + ")</small><br>" +
                                    response.data[i].mezua +
                                "</div>" +
                                "<button type='button' class='btn btn-sm btn-outline-danger' onclick='deleteId(" + response.data[i].id_iruzkina + ")'>del</button>" +
                            "</li>";
                    }
                }
            },
            error: function (xhr) {
                alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
            }
        });
    }

    function insert() {
        var user = JSON.parse(sessionStorage.getItem('user'));
        var izenburua = document.getElementById('inIzenburua').value;
        var mezua = document.getElementById('inMezua').value;

        var paramData = {
            'id_erabiltzailea': user.id_erabiltzailea,
            'izenburua': izenburua,
            'mezua': mezua
        };

        $.ajax({
            url: "./PHP/insert/index.php",
            type: 'POST',
            dataType: 'json',
            data: { param: JSON.stringify(paramData) },
            success: function (response) {
                alert(response.msg);
                document.getElementById('inIzenburua').value = "";
                document.getElementById('inMezua').value = "";
                getAll();
            },
            error: function (xhr) {
                alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
            }
        });
    }

    function deleteId(idValue) {
        var paramData = {
            'id': idValue
        };

        $.ajax({
            url: "./PHP/deleteId/index.php",
            type: 'POST',
            dataType: 'json',
            data: { param: JSON.stringify(paramData) },
            success: function (response) {
                alert(response.msg);
                getAll();
            },
            error: function (xhr) {
                alert("An AJAX error occured: " + xhr.status + " " + xhr.statusText);
            }
        });
    }