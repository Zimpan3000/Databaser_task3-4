import PortalConnection

def pause():
  input("Press Enter to continue...")
  print("")

if __name__ == "__main__":        
    c = PortalConnection.PortalConnection()
    
    # Write your tests here. Add/remove calls to pause() as desired. 
    
    print("Test 1:")
    print(c.unregister("2222222222", "CCC333"))
    print(c.getInfo("2222222222"))
    pause()
    
    print("Test 2:")
    print(c.register("2222222222", "CCC333")); 
    print(c.getInfo("2222222222"))
    pause()


    print("Test 3: Already on waiting list")
    print(c.register("5555555555", "CCC333"))
    pause()

    print("Test 4: Missing prerequisites")
    print(c.register("2222222222", "CCC444"))
    pause()

    print("Test 5: Course does not exist")
    print(c.register("1111111111", "XXX999"))
    pause()

    print("Test 6: Valid unregistration")
    print(c.unregister("1111111111", "CCC333"))
    pause()

    print("Test 7: Student is not registered")
    print(c.unregister("1111111111", "CCC333"))
    pause()

    print("Test 8: Course does not exist")
    print(c.unregister("1111111111", "XXX999"))
    pause()
    