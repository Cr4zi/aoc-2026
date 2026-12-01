with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Hashed_Maps;


procedure Main is
   function Integer_Hash (Key : Integer) return Ada.Containers.Hash_Type is
      (Ada.Containers.Hash_Type'Mod (Key));

   package Integer_Hashed_Maps is new
      Ada.Containers.Hashed_Maps
         (Key_Type => Integer,
         Element_Type => Integer,
         Hash => Integer_Hash,
         Equivalent_Keys => "=");

   use Integer_Hashed_Maps;

   Input : File_Type;
   Input_Name : constant String := "input";
   Occurences : Map;

   function Part_One return Integer is
      Top_Three : array (1..3) of Cursor;

      Result : Integer := 1;
   begin
      for Pair in Occurences.Iterate loop 
         for I in Top_Three'Range loop
            if Top_Three (I) = No_Element
               or else Element (Pair) > Element (Top_Three (I)) then

               Top_Three (I+1 .. Top_Three'Last) := Top_Three(I .. Top_Three'Last-1);

               Top_Three (I) := Pair;
               exit;
            end if;
         end loop;
      end loop;

      for I in Top_Three'Range loop
         Result := Result * Key (Top_Three (I));
      end loop;

      return Result;
   end Part_One;

   function Part_Two return Integer is
      Bottom_Three : array (1..3) of Cursor;

      Result : Integer := 1;
   begin
      for Pair in Occurences.Iterate loop
         for I in Bottom_Three'Range loop
            if Bottom_Three (I) = No_Element
               or else Element (Pair) < Element (Bottom_Three (I)) then

               Bottom_Three (I+1 .. Bottom_Three'Last) := Bottom_Three(I .. Bottom_Three'Last-1);

               Bottom_Three (I) := Pair;
               exit;
            end if;
         end loop;
      end loop;

      for I in Bottom_Three'Range loop
         Result := Result * Key (Bottom_Three (I));
      end loop;

      return Result;
   end Part_Two;

   Pos : Cursor;
   Inserted : Boolean;
   Cur_Id : Integer;
begin
   Open (Input, In_File, Input_Name);
   while not End_Of_File (Input) loop
      Cur_Id := Integer'Value (Get_Line (Input));
      Occurences.Insert (Key => Cur_Id, New_Item => 0, Position => Pos, Inserted => Inserted);
      Occurences (Cur_Id) := Occurences (Cur_Id) + 1;
   end loop;

   Put_Line ("Part one: " & Part_One'Image);
   Put_Line ("Part two: " & Part_Two'Image);

   Close (Input);
end Main;
