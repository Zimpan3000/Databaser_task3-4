import psycopg2


class PortalConnection:
    def __init__(self):
        self.conn = psycopg2.connect(
            host="localhost",
            user="postgres",
            password="Chalmers123")
        self.conn.autocommit = True

    def getInfo(self,student):
      with self.conn.cursor() as cur:
        # Using jsonb_pretty to get more readable results
        sql = """
                SELECT jsonb_pretty(jsonData)
                FROM StudentData
                WHERE idnr = %s
              """
        cur.execute(sql, (student,))
        res = cur.fetchone()
        if res:
            return (str(res[0]))
        else:
            return """{"student":"Not found :("}"""

    def register(self, student, courseCode):
        try:
            with self.conn.cursor() as cur:
                sql = """ INSERT INTO Registrations VALUES(%s,%s)"""
                cur.execute(sql,(student,courseCode))
            
                return '{"success":true}'


            
        except psycopg2.Error as e:
            message = getError(e)
            return '{"success":false, "error": "'+message+'"}'

    def unregister(self, student, courseCode):
        try:
            with self.conn.cursor() as cur:
                #sql = """DELETE FROM Registrations WHERE student = %s AND course = %s"""
                sql = f"DELETE FROM Registrations WHERE student = '{student}' AND course = '{courseCode}'"
                #cur.execute(sql, (student, courseCode))
                cur.execute(sql)
               

                if cur.rowcount == 0:
                    return '{"success":false, "error":"Student is not registered"}'

            return '{"success":true}'
        
        except psycopg2.Error as e:
            message = getError(e)
            return '{"success":false, "error": "'+message+'"}'

def getError(e):
    message = repr(e)
    message = message.replace("\\n"," ")
    message = message.replace("\"","\\\"")
    return message

