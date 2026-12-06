with Ada.Containers.Doubly_Linked_Lists;
with Ada.Text_IO;
with Ada.Containers.Hashed_Sets;
with Ada.Containers.Hashed_Maps;
with Ada.Containers.Doubly_Linked_Lists;
with Ada.Strings.Fixed;
with Interfaces;

procedure Main is
   function Natural_Hash (Key : Natural) return Ada.Containers.Hash_Type is
      (Ada.Containers.Hash_Type'Mod (Key));

   Input_File : Ada.Text_IO.File_Type;

   package Natural_Hashed_Map is new
      Ada.Containers.Hashed_Maps
         (Key_Type => Natural,
         Element_Type => Natural,
         Hash => Natural_Hash,
         Equivalent_Keys => "=");

   package Natural_Hashed_Set is new
      Ada.Containers.Hashed_Sets
         (Element_Type => Natural,
         Hash => Natural_Hash,
         Equivalent_Elements => "=");

   type Node is record
      Id : Natural;
      Neighbors : Natural_Hashed_Set.Set;
   end record;

   package Node_Hashed_Maps is new
      Ada.Containers.Hashed_Maps
         (Key_Type => Natural,
         Element_Type => Node,
         Hash => Natural_Hash,
         Equivalent_Keys => "=");

   use type Interfaces.Unsigned_8;
   package Mask_Hashed_Map is new
      Ada.Containers.Hashed_Maps
         (Key_Type        => Natural,
          Element_Type    => Interfaces.Unsigned_8,
          Hash            => Natural_Hash,
          Equivalent_Keys => "=");

   type Node_Bit_Pair is record
      Node_Id : Natural;
      Bit_Mask : Interfaces.Unsigned_8;
   end record;

   package Pair_Doubly_List is new
      Ada.Containers.Doubly_Linked_Lists
         (Element_Type => Node_Bit_Pair);

   Graph : Node_Hashed_Maps.Map;

   procedure Insert_Into_Graph (Source, Neighbor : Natural) is
   begin
      if Graph.Contains (Source) then
         Graph (Source).Neighbors.Include (Neighbor);
      else
         Graph.Insert (Key => Source, New_Item => (Id => Source, Neighbors => Natural_Hashed_Set.To_Set(New_Item => Neighbor)));
      end if;
   end Insert_Into_Graph;

   procedure Parse_Line (Line : String) 
      with Pre => Line'Length > 0
   is
      Idx : Natural;
      Start : Natural;

      Pos : Natural;
      Source : Natural;
      Cur_Node : Natural;
   begin
      Idx := Ada.Strings.Fixed.Index (Line, "-");
      Source := Natural'Value (Line (Line'First .. Idx-1));

      Pos := Idx + 1;
      while Pos <= Line'Last loop
         Idx := Ada.Strings.Fixed.Index(Line, ",", Pos);
         if Idx = 0 then
            Idx := Line'Last + 1;
         end if;

         Cur_Node := Natural'Value (Line (Pos .. Idx-1));

         Insert_Into_Graph (Source, Cur_Node);
         Insert_Into_Graph (Cur_Node, Source);

         Pos := Idx + 1;
      end loop;
   end Parse_Line;

   function Part_One return Natural is
      Queue : Pair_Doubly_List.List;
      Visited : Mask_Hashed_Map.Map;
      Bit : Interfaces.Unsigned_8 := 0;
      All_Bits : Interfaces.Unsigned_8 := 0;
      Current : Node_Bit_Pair;
   begin
      for Vertex in Graph.Iterate loop
         if Natural (Graph (Vertex).Neighbors.Length) = 2 then
            Bit := (if Bit = 0 then 1 else Interfaces.Shift_Left(Bit, 1));
            All_Bits := All_Bits or Bit;

            Queue.Append (New_Item => (Node_Id => Node_Hashed_Maps.Key (Vertex), Bit_Mask => Bit));
            Visited.Include (Key => Node_Hashed_Maps.Key (Vertex), New_Item => Bit);
         end if;
      end loop;

      while not Queue.Is_Empty loop
         Current := Queue.First_Element;
         Queue.Delete_First;

         for Neighbor of Graph (Current.Node_Id).Neighbors loop
            declare
               Cursor : constant Mask_Hashed_Map.Cursor := Visited.Find (Neighbor);
               Old_Mask : Interfaces.Unsigned_8;
               New_Mask : Interfaces.Unsigned_8;
            begin
               if Mask_Hashed_Map.Has_Element (Cursor) then
                  Old_Mask := Mask_Hashed_Map.Element (Cursor);

                  if (Old_Mask and Current.Bit_Mask) = 0 then
                     New_Mask := Old_Mask or Current.Bit_Mask;

                     if New_Mask = All_Bits then
                        return Neighbor;
                     end if;
                     Visited.Replace_Element (Cursor, New_Mask);
                     Queue.Append ((Node_Id => Neighbor, Bit_Mask => Current.Bit_Mask));
                  end if;
               else
                  Visited.Insert (Key => Neighbor, New_Item => Current.Bit_Mask);
                  Queue.Append ((Node_Id => Neighbor, Bit_Mask => Current.Bit_Mask));
               end if;
            end;
         end loop;
      end loop;

      return 0;
   end Part_One;

begin
   Ada.Text_IO.Open (Input_File, Ada.Text_IO.In_File, "input");

   while not Ada.Text_IO.End_Of_File (Input_File) loop
      Parse_Line (Ada.Text_IO.Get_Line (Input_File));
   end loop;

   Ada.Text_IO.Put_Line ("Part One:" & Part_One'Image );

   Ada.Text_IO.Close (Input_File);
end Main;
