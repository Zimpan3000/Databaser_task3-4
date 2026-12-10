from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, unquote
import PortalConnection

hostName = "localhost"
serverPort = 8080

conn = PortalConnection.PortalConnection()

class PortalServer(BaseHTTPRequestHandler):
    def do_GET(self):
        print(self.path)
        pth = self.path
        if pth == "/":
            self.send_response(200)
            self.send_header("Content-type", "text/html")
            self.end_headers()
            self.wfile.write(bytes(
                    """<!doctype html>
                    <html lang="en">
                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Student Portal - Login</title>
                        <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.3.1/css/bootstrap.min.css" integrity="sha384-ggOyR0iXCbMQv3Xipma34MD+dH/1fQ784/j6cY/iJTQUOhcWr7x9JvoRxT2MZw1T" crossorigin="anonymous">
                    </head>
                    <body class="bg-light d-flex flex-column min-vh-100">
                        <nav class="navbar navbar-dark bg-primary shadow-sm">
                            <div class="container">
                                <span class="navbar-brand mb-0 h1">Student Course Portal</span>
                            </div>
                        </nav>

                        <div class="container my-auto py-5">
                            <div class="row justify-content-center">
                                <div class="col-md-6 col-lg-4">
                                    <div class="card shadow-sm">
                                        <div class="card-body p-4">
                                            <h4 class="card-title text-center mb-3">Student Login</h4>
                                            <p class="text-muted text-center small mb-4">Enter your Student ID to view your courses and registration status.</p>
                                            <form action="run">
                                                <div class="input-group">
                                                    <input type="text" name="student" class="form-control" placeholder="Student ID" required autofocus>
                                                    <div class="input-group-append">
                                                        <button class="btn btn-primary" type="submit">Log in</button>
                                                    </div>
                                                </div>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </body>
                    </html>""", "utf-8"))
        elif pth.startswith("/run"):
            self.send_response(200)
            self.send_header("Content-type", "text/html")
            self.end_headers()
            self.wfile.write(bytes(
             """
                                <!DOCTYPE html>
                                <html lang="en">
                                <head>
                                    <meta charset="UTF-8">
                                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                                    <meta http-equiv="X-UA-Compatible" content="ie=edge">
                                    <title>Student Portal</title>
                                    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.3.1/css/bootstrap.min.css" integrity="sha384-ggOyR0iXCbMQv3Xipma34MD+dH/1fQ784/j6cY/iJTQUOhcWr7x9JvoRxT2MZw1T" crossorigin="anonymous">
                                </head>
                                <body class="bg-light">
                                    <nav class="navbar navbar-dark bg-primary mb-4 shadow-sm">
                                        <div class="container">
                                            <span class="navbar-brand mb-0 h1">Student Course Portal</span>
                                            <button id="getData" class="btn btn-outline-light btn-sm">Refresh Info</button>
                                        </div>
                                    </nav>

                                    <div class="container pb-5">
                                        <!-- Course Registration Controls -->
                                        <div class="card shadow-sm mb-4">
                                            <div class="card-body">
                                                <h5 class="card-title">Course Management</h5>
                                                <div class="form-inline">
                                                    <input type="text" id="code" class="form-control mr-2 mb-2 mb-sm-0" placeholder="Course code (e.g. TDA357)">
                                                    <button id="register" class="btn btn-success mr-2">Register</button>
                                                    <button id="unregister" class="btn btn-danger">Unregister</button>
                                                </div>
                                                <div id="result" class="mt-3"></div>
                                            </div>
                                        </div>

                                        <!-- Student Information & Courses -->
                                        <div id="info">
                                            <div class="text-center text-muted py-5">Loading student data...</div>
                                        </div>
                                    </div>

                                    <script>
                                        const urlParams = new URLSearchParams(window.location.search);
                                        const studentId = urlParams.get('student');

                                        document.getElementById('getData').addEventListener('click', getData);
                                        document.getElementById('register').addEventListener('click', register);
                                        document.getElementById('unregister').addEventListener('click', unregister);

                                        getData();

                                        function showAlert(title, message, isSuccess) {
                                            const type = isSuccess ? 'alert-success' : 'alert-danger';
                                            document.getElementById('result').innerHTML = `
                                                <div class="alert ${type} mb-0" role="alert">
                                                    <strong>${title}:</strong> ${message}
                                                </div>`;
                                        }

                                        async function getData() {
                                            try {
                                                const res = await fetch(`info?student=${encodeURIComponent(studentId)}`);
                                                const data = await res.json();

                                                const finishedItems = (data.finished || []).map(course => `
                                                    <li class="list-group-item d-flex justify-content-between align-items-center">
                                                        <div>
                                                            <strong>${course.course}</strong> <span class="text-muted">(${course.code})</span>
                                                            <br><small class="text-muted">${course.credits} credits</small>
                                                        </div>
                                                        <span class="badge badge-primary badge-pill">Grade: ${course.grade}</span>
                                                    </li>
                                                `).join('') || '<li class="list-group-item text-muted">No completed courses yet.</li>';

                                                const registeredItems = (data.registered || []).map(course => `
                                                    <li class="list-group-item d-flex justify-content-between align-items-center">
                                                        <div>
                                                            <strong>${course.course}</strong> <span class="text-muted">(${course.code})</span>
                                                            <br>
                                                            <small class="text-info">
                                                                Status: ${course.status}${course.position ? ` (Queue position: ${course.position})` : ''}
                                                            </small>
                                                        </div>
                                                        <button class="btn btn-outline-danger btn-sm" onclick="unreg('${course.code}')">Unregister</button>
                                                    </li>
                                                `).join('') || '<li class="list-group-item text-muted">Not registered for any courses.</li>';

                                                const gradBadge = data.canGraduate
                                                    ? '<span class="badge badge-success">Yes</span>'
                                                    : '<span class="badge badge-secondary">No</span>';

                                                document.getElementById('info').innerHTML = `
                                                    <div class="row">
                                                        <!-- Profile Card -->
                                                        <div class="col-md-6 mb-4">
                                                            <div class="card shadow-sm h-100">
                                                                <div class="card-header bg-white font-weight-bold">Student Profile</div>
                                                                <div class="card-body">
                                                                    <p class="mb-2"><strong>Name:</strong> ${data.name}</p>
                                                                    <p class="mb-2"><strong>Student ID:</strong> ${data.student}</p>
                                                                    <p class="mb-2"><strong>Login:</strong> ${data.login}</p>
                                                                    <p class="mb-2"><strong>Program:</strong> ${data.program}</p>
                                                                    <p class="mb-0"><strong>Branch:</strong> ${data.branch || 'Not selected'}</p>
                                                                </div>
                                                            </div>
                                                        </div>

                                                        <!-- Academic Summary Card -->
                                                        <div class="col-md-6 mb-4">
                                                            <div class="card shadow-sm h-100">
                                                                <div class="card-header bg-white font-weight-bold">Academic Summary</div>
                                                                <div class="card-body">
                                                                    <p class="mb-2"><strong>Total Credits:</strong> ${data.totalCredits}</p>
                                                                    <p class="mb-2"><strong>Math Credits:</strong> ${data.mathCredits}</p>
                                                                    <p class="mb-2"><strong>Seminar Courses Passed:</strong> ${data.seminarCourses}</p>
                                                                    <p class="mb-0"><strong>Ready for Graduation:</strong> ${gradBadge}</p>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>

                                                    <div class="row">
                                                        <!-- Registered Courses -->
                                                        <div class="col-md-6 mb-4">
                                                            <div class="card shadow-sm">
                                                                <div class="card-header bg-white font-weight-bold">Registered Courses</div>
                                                                <ul class="list-group list-group-flush">${registeredItems}</ul>
                                                            </div>
                                                        </div>

                                                        <!-- Completed Courses -->
                                                        <div class="col-md-6 mb-4">
                                                            <div class="card shadow-sm">
                                                                <div class="card-header bg-white font-weight-bold">Completed Courses</div>
                                                                <ul class="list-group list-group-flush">${finishedItems}</ul>
                                                            </div>
                                                        </div>
                                                    </div>
                                                `;
                                            } catch (err) {
                                                alert(`There was an error fetching data: ${err}`);
                                            }
                                        }

                                        async function register() {
                                            const code = document.getElementById('code').value.trim();
                                            if (!code) return;

                                            try {
                                                const res = await fetch(`reg?student=${encodeURIComponent(studentId)}&course=${encodeURIComponent(code)}`);
                                                const data = await res.json();

                                                if (data.success) {
                                                    showAlert('Registration Successful', `Registered for ${code}.`, true);
                                                    document.getElementById('code').value = '';
                                                } else {
                                                    showAlert('Registration Failed', data.error, false);
                                                }
                                                getData();
                                            } catch (err) {
                                                alert(`There was an error: ${err}`);
                                            }
                                        }

                                        async function unreg(code) {
                                            try {
                                                const res = await fetch(`unreg?student=${encodeURIComponent(studentId)}&course=${encodeURIComponent(code)}`);
                                                const data = await res.json();

                                                if (data.success) {
                                                    showAlert('Unregistration Successful', `Removed from ${code}.`, true);
                                                } else {
                                                    showAlert('Unregistration Failed', data.error, false);
                                                }
                                                getData();
                                            } catch (err) {
                                                alert(`There was an error: ${err}`);
                                            }
                                        }

                                        function unregister() {
                                            const code = document.getElementById('code').value.trim();
                                            if (code) {
                                                unreg(code);
                                                document.getElementById('code').value = '';
                                            }
                                        }
                                    </script>
                                </body>
                                </html>
                """, "utf-8"))
        elif pth.startswith("/info"):
            query = urlparse(self.path).query
            query_components = dict(qc.split("=") for qc in query.split("&"))
            st = query_components["student"]
            self.send_response(200)
            self.send_header("Content-type", "application/json")
            self.end_headers()
            self.wfile.write(bytes(conn.getInfo(st), "utf-8"))

        elif pth.startswith("/reg"):
            query = urlparse(self.path).query
            query_components = dict(qc.split("=") for qc in query.split("&"))
            st = unquote(query_components["student"])
            co = unquote(query_components["course"])
            self.send_response(200)
            self.send_header("Content-type", "application/json")
            self.end_headers()
            self.wfile.write(bytes(conn.register(st, co), "utf-8"))

        elif pth.startswith("/unreg"):
            query = urlparse(self.path).query
            query_components = dict(qc.split("=") for qc in query.split("&"))
            st = unquote(query_components["student"])
            co = unquote(query_components["course"])
            self.send_response(200)
            self.send_header("Content-type", "application/json")
            self.end_headers()
            self.wfile.write(bytes(conn.unregister(st, co), "utf-8"))

        else:
            self.send_response(404,message='Not Found')
            self.end_headers()


if __name__ == "__main__":
    webServer = HTTPServer((hostName, serverPort), PortalServer)
    print("Server started http://%s:%s" % (hostName, serverPort))

    try:
        webServer.serve_forever()
    except KeyboardInterrupt:
        pass

    webServer.server_close()
    print("Server stopped.")