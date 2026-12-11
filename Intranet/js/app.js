// Intranet Core - jQuery/$.ajax gabe: nabigatzailearen fetch() erabiltzen da.

document.addEventListener("DOMContentLoaded", function () {

    if (document.getElementById('btnLogin')) {
        document.getElementById('btnLogin').addEventListener('click', login);
        // Enter sakatuta ere sartu
        document.getElementById('inPass').addEventListener('keydown', function (e) {
            if (e.key === 'Enter') login();
        });
    }

    if (document.getElementById('idContainerGet')) {
        var user = JSON.parse(sessionStorage.getItem('user'));
        if (!user) {
            window.location.href = "index.html";
            return;
        }

        document.getElementById('userInfo').textContent =
            "Erabiltzailea: " + user.izena_abizenak + " (" + user.rola + ")";

        getAll(); // web-orria kargatu bezain laster

        document.getElementById('btnInsert').addEventListener('click', insert);
        document.getElementById('btnLogout').addEventListener('click', logout);
        if (document.getElementById('btnKudeaketa')) {
            document.getElementById('btnKudeaketa').addEventListener('click', toggleKudeaketa);
        }
    }
});


// PHP-ra bidali: PHP-k $_POST['param'] irakurtzen du (JSON testua)
function postParam(url, paramData) {
    var body = new URLSearchParams();
    body.append('param', JSON.stringify(paramData));
    return fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: body
    }).then(erantzunaJSON);
}

function getJSON(url) {
    return fetch(url).then(erantzunaJSON);
}

function erantzunaJSON(res) {
    if (!res.ok) throw new Error(res.status + " " + res.statusText);
    return res.json();
}

function errorea(err) {
    alert("Errorea zerbitzariarekin: " + err.message);
}

function ihes(testua) {
    var div = document.createElement('div');
    div.textContent = testua == null ? "" : String(testua);
    return div.innerHTML;
}

// ---------- Ekintzak ----------

function login() {
    var paramData = {
        'username': document.getElementById('inUser').value,
        'password': document.getElementById('inPass').value
    };

    postParam("./PHP/login/index.php", paramData)
        .then(function (response) {
            if (response.msg == "success") {
                sessionStorage.setItem('user', JSON.stringify(response.data));
                window.location.href = "home.html";
            } else {
                alert(response.msg);
            }
        })
        .catch(errorea);
}

function logout() {
    sessionStorage.removeItem('user');
    window.location.href = "index.html";
}

var iruzkinak = [];

function getAll() {
    getJSON("./PHP/getAll/index.php")
        .then(function (response) {
            if (response.msg == "error") {
                alert(response.msg);
                return;
            }
            iruzkinak = response.data || [];

            var html = "<ul id='idComments' class='list-group mb-4'>";
            for (var i = 0; i < iruzkinak.length; i++) {
                var r = iruzkinak[i];
                html +=
                    "<li class='list-group-item'>" +
                        "<strong>" + ihes(r.izenburua) + "</strong> - <small class='text-muted'>" +
                        ihes(r.izena_abizenak) + " (" + ihes(r.argitaratze_data) + ")</small><br>" +
                        ihes(r.mezua) +
                    "</li>";
            }
            if (iruzkinak.length === 0) {
                html += "<li class='list-group-item text-muted'>Ez dago iruzkinik.</li>";
            }
            html += "</ul>";
            document.getElementById('idContainerGet').innerHTML = html;

            marraztuKudeaketa();
        })
        .catch(errorea);
}

function insert() {
    var user = JSON.parse(sessionStorage.getItem('user'));
    var paramData = {
        'id_erabiltzailea': user.id_erabiltzailea,
        'izenburua': document.getElementById('inIzenburua').value,
        'mezua': document.getElementById('inMezua').value
    };

    postParam("./PHP/insert/index.php", paramData)
        .then(function (response) {
            alert(response.msg);
            document.getElementById('inIzenburua').value = "";
            document.getElementById('inMezua').value = "";
            getAll();
        })
        .catch(errorea);
}

function deleteId(idValue) {
    if (!confirm("Iruzkina ezabatu?")) return;

    postParam("./PHP/deleteId/index.php", { 'id': idValue })
        .then(function (response) {
            alert(response.msg);
            getAll();
        })
        .catch(errorea);
}

// ---------- Kudeaketa panela ----------

function toggleKudeaketa() {
    var panel = document.getElementById('panelKudeaketa');
    panel.style.display = (panel.style.display === 'none') ? 'block' : 'none';
    marraztuKudeaketa();
}

function marraztuKudeaketa() {
    var lista = document.getElementById('kudeaketaList');
    if (!lista) return;

    var html = "<ul class='list-group'>";
    for (var i = 0; i < iruzkinak.length; i++) {
        var r = iruzkinak[i];
        html +=
            "<li class='list-group-item d-flex justify-content-between align-items-center'>" +
                "<span><strong>" + ihes(r.izenburua) + "</strong> - " + ihes(r.izena_abizenak) + "</span>" +
                "<button type='button' class='btn btn-sm btn-outline-danger' onclick='deleteId(" +
                    Number(r.id_iruzkina) + ")'>Ezabatu</button>" +
            "</li>";
    }
    if (iruzkinak.length === 0) {
        html += "<li class='list-group-item text-muted'>Ez dago iruzkinik.</li>";
    }
    html += "</ul>";
    lista.innerHTML = html;
}
